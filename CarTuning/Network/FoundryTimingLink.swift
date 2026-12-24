import Foundation
import Combine

enum FoundryTimingHost {
    nonisolated static let production = URL(string: "wss://car.cartuninggarage.com/v1/timing")!

    #if DEBUG
    private struct FoundryHealthReply: Decodable {
        let service: String
        let v: Int
        let socket: String
    }

    static func localOrProduction() async -> URL {
        await withTaskGroup(of: URL?.self) { group in
            for port in [8787, 43871] {
                group.addTask { await probe(port: port) }
            }
            for await match in group {
                if let match {
                    group.cancelAll()
                    return match
                }
            }
            return production
        }
    }

    private static func probe(port: Int) async -> URL? {
        let healthURL = URL(string: "http://127.0.0.1:\(port)/api/health")!
        var request = URLRequest(url: healthURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 0.45)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        guard let (body, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse, http.statusCode == 200, http.url == healthURL,
              let info = try? JSONDecoder().decode(FoundryHealthReply.self, from: body),
              info.service == "camber-timing", info.v == 1, info.socket == "/v1/timing"
        else { return nil }
        return URL(string: "ws://127.0.0.1:\(port)/v1/timing")
    }
    #endif
}

struct FoundryLapEntry: Codable, Equatable, Identifiable {
    let id: UUID
    let carID: String
    let circuitID: String
    let carName: String
    let circuitName: String
    let lapMS: Int

    var clock: String {
        String(format: "%d:%02d.%03d", lapMS / 60_000, (lapMS / 1_000) % 60, lapMS % 1_000)
    }

    var isValid: Bool {
        (1_000...3_600_000).contains(lapMS)
            && !carID.isEmpty && !circuitID.isEmpty
            && (1...72).contains(carName.count) && (1...72).contains(circuitName.count)
    }

    nonisolated static func faster(_ first: Self, _ second: Self) -> Bool {
        if first.lapMS != second.lapMS { return first.lapMS < second.lapMS }
        return first.id.uuidString < second.id.uuidString
    }
}

private struct FoundryTimingArchive: Codable {
    var local: [FoundryLapEntry] = []
    var pending: [FoundryLapEntry] = []
    var community: [FoundryLapEntry] = []
}

private struct FoundryTowerFrame: Decodable {
    let v: Int
    let type: String
    let id: UUID?
    let entries: [FoundryLapEntry]?
}

private struct FoundrySubmission: Encodable {
    struct FoundryRunPayload: Encodable {
        let id: UUID
        let carID: String
        let circuitID: String
        let lapMS: Int
    }

    let v = 1
    let type = "submit"
    let run: FoundryRunPayload

    init(_ lap: FoundryLapEntry) {
        run = FoundryRunPayload(id: lap.id, carID: lap.carID, circuitID: lap.circuitID, lapMS: lap.lapMS)
    }
}

@MainActor
final class FoundryTimingLink: ObservableObject {
    enum FoundryConnectionPhase: String {
        case idle = "Standby"
        case connecting = "Connecting"
        case live = "Live"
        case offline = "Offline"
    }

    @Published private var archive: FoundryTimingArchive
    @Published private(set) var status: FoundryConnectionPhase = .idle

    var local: [FoundryLapEntry] { archive.local }
    var community: [FoundryLapEntry] { archive.community }
    var pendingCount: Int { archive.pending.count }

    private let endpoint: URL?
    private var routing: Task<Void, Never>?
    private let defaults: UserDefaults
    private let storageKey = "works.camber.timing.v1"
    private var foreground = false
    private var watching = false
    private var attempts = 0
    private var inFlight: UUID?
    private var lastReceipt = Date.distantPast
    private var submissionStart = Date.distantPast
    private var socket: URLSessionWebSocketTask?
    private var receiver: Task<Void, Never>?
    private var heartbeat: Task<Void, Never>?
    private var retry: Task<Void, Never>?
    private var subscription: AnyCancellable?

    init(endpoint: URL? = nil, defaults: UserDefaults = .standard) {
        self.endpoint = endpoint
        self.defaults = defaults
        archive = defaults.data(forKey: storageKey)
            .flatMap { try? JSONDecoder().decode(FoundryTimingArchive.self, from: $0) } ?? FoundryTimingArchive()
        subscription = NotificationCenter.default.publisher(for: .alloyLapRecorded)
            .sink { [weak self] notification in self?.collect(notification) }
    }

    func setActive(_ active: Bool) {
        foreground = active
        reconcile()
    }

    func setWatching(_ visible: Bool) {
        watching = visible
        reconcile()
    }

    func refresh() {
        guard foreground else { return }
        if let socket, status == .live {
            send(#"{"v":1,"type":"refresh"}"#, using: socket)
        } else {
            disconnect()
            reconnect()
        }
    }

    private func collect(_ notification: Notification) {
        guard let info = notification.userInfo,
              let rawID = info["runID"] as? String, let id = UUID(uuidString: rawID),
              let carID = info["carID"] as? String, let carName = info["carName"] as? String,
              let circuitID = info["circuitID"] as? String, let circuitName = info["circuitName"] as? String,
              let seconds = info["seconds"] as? Double, seconds.isFinite, (1...3600).contains(seconds)
        else { return }
        let entry = FoundryLapEntry(id: id, carID: carID, circuitID: circuitID, carName: carName,
                                    circuitName: circuitName, lapMS: Int((seconds * 1000).rounded()))
        guard entry.isValid, !archive.local.contains(where: { $0.id == id }) else { return }
        archive.local.insert(entry, at: 0)
        archive.local = Array(archive.local.prefix(300))
        archive.pending.append(entry)
        let candidates = archive.pending.filter { $0.circuitID == circuitID }.sorted(by: FoundryLapEntry.faster)
        let leaders = Set(candidates.prefix(10).map(\.id))
        archive.pending.removeAll { $0.circuitID == circuitID && !leaders.contains($0.id) && $0.id != inFlight }
        save()
        reconcile()
        sendNext()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(archive) { defaults.set(data, forKey: storageKey) }
    }

    private var needsConnection: Bool { foreground && (watching || !archive.pending.isEmpty) }

    private func reconcile() {
        if needsConnection {
            if socket == nil && retry == nil { reconnect() }
        } else {
            disconnect()
            attempts = 0
            status = .idle
        }
    }

    private func reconnect() {
        guard needsConnection, socket == nil, routing == nil else { return }
        status = .connecting
        #if DEBUG && targetEnvironment(simulator)
        if endpoint == nil {
            routing = Task { [weak self] in
                let selected = await FoundryTimingHost.localOrProduction()
                guard !Task.isCancelled, let self else { return }
                self.routing = nil
                if self.needsConnection { self.open(selected) }
            }
            return
        }
        #endif
        open(endpoint ?? FoundryTimingHost.production)
    }

    private func open(_ endpoint: URL) {
        var request = URLRequest(url: endpoint)
        request.timeoutInterval = 10
        let connection = URLSession.shared.webSocketTask(with: request)
        connection.maximumMessageSize = 1_048_576
        socket = connection
        lastReceipt = Date()
        connection.resume()
        receiver = Task { [weak self] in
            do {
                while !Task.isCancelled {
                    let message = try await connection.receive()
                    guard let self, self.socket === connection else { return }
                    switch message {
                    case .string(let value): try self.receive(Data(value.utf8))
                    case .data(let data): try self.receive(data)
                    @unknown default: throw URLError(.cannotDecodeContentData)
                    }
                }
            } catch { self?.failed(connection) }
        }
        heartbeat = Task { [weak self] in
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 20_000_000_000) } catch { return }
                guard let self, self.socket === connection else { return }
                let stalled = Date().timeIntervalSince(self.lastReceipt) > 48
                let overdue = self.inFlight != nil && Date().timeIntervalSince(self.submissionStart) > 22
                if self.status != .live || stalled || overdue {
                    self.failed(connection)
                    return
                }
                self.send(#"{"v":1,"type":"refresh"}"#, using: connection)
            }
        }
    }

    private func receive(_ data: Data) throws {
        let frame = try JSONDecoder().decode(FoundryTowerFrame.self, from: data)
        guard frame.v == 1 else { throw URLError(.cannotDecodeContentData) }
        lastReceipt = Date()
        switch frame.type {
        case "snapshot":
            guard let entries = frame.entries, entries.count <= 4000, entries.allSatisfy(\.isValid)
            else { throw URLError(.cannotDecodeContentData) }
            status = .live
            attempts = 0
            if archive.community != entries {
                archive.community = entries
                save()
            }
            sendNext()
        case "ack", "rejected":
            guard let id = frame.id, inFlight == id else { return }
            archive.pending.removeAll { $0.id == id }
            inFlight = nil
            save()
            sendNext()
            reconcile()
        default:
            throw URLError(.cannotDecodeContentData)
        }
    }

    private func sendNext() {
        guard let socket, status == .live, inFlight == nil, let next = archive.pending.first,
              let data = try? JSONEncoder().encode(FoundrySubmission(next)),
              let value = String(data: data, encoding: .utf8) else { return }
        inFlight = next.id
        submissionStart = Date()
        send(value, using: socket)
    }

    private func send(_ text: String, using connection: URLSessionWebSocketTask) {
        Task { [weak self] in
            do { try await connection.send(.string(text)) }
            catch { self?.failed(connection) }
        }
    }

    private func failed(_ connection: URLSessionWebSocketTask) {
        guard socket === connection else { return }
        disconnect()
        guard needsConnection else { status = .idle; return }
        status = .offline
        attempts = min(attempts + 1, 6)
        let seconds = UInt64(1 << attempts)
        retry = Task { [weak self] in
            do { try await Task.sleep(nanoseconds: seconds * 1_000_000_000) } catch { return }
            self?.retry = nil
            self?.reconcile()
        }
    }

    private func disconnect() {
        routing?.cancel()
        routing = nil
        retry?.cancel()
        retry = nil
        receiver?.cancel()
        receiver = nil
        heartbeat?.cancel()
        heartbeat = nil
        let old = socket
        socket = nil
        old?.cancel(with: .goingAway, reason: nil)
        inFlight = nil
    }
}
