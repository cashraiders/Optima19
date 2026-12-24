import SwiftUI

struct FoundryTimingBoard: View {
    private enum FoundryTimingScope: String, CaseIterable {
        case workshop = "My workshop"
        case community = "Community"
    }

    @EnvironmentObject private var timing: FoundryTimingLink
    @State private var board: FoundryTimingScope = .workshop

    var body: some View {
        FoundryPageFrame("Circuit control", "Timing tower") {
            linkPanel()
            Picker("Results", selection: $board) {
                ForEach(FoundryTimingScope.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            if entries.isEmpty {
                emptyBoard()
            } else {
                let groups = Dictionary(grouping: entries, by: \.circuitName)
                ForEach(groups.keys.sorted(), id: \.self) { course in
                    courseResults(course, entries: groups[course] ?? [])
                }
            }
        }
        .onAppear { timing.setWatching(true) }
        .onDisappear { timing.setWatching(false) }
    }

    private var entries: [FoundryLapEntry] {
        board == .workshop ? timing.local : timing.community
    }

    private func linkPanel() -> some View {
        FoundryBlock {
            HStack(spacing: 12) {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.system(size: 21, weight: .medium))
                    .foregroundStyle(FoundryInk.orange)
                    .padding(11).background(FoundryInk.dark, in: RoundedRectangle(cornerRadius: 12))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 5) {
                    Text("Timing link").font(FoundryInk.body(16, .semibold))
                    Text(linkDetail).font(FoundryInk.mono(10))
                        .foregroundStyle(FoundryInk.secondary)
                }
                Spacer()
                Button(action: timing.refresh) {
                    Image(systemName: "arrow.clockwise").frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Refresh timing board")
            }
        }
    }

    private var linkDetail: String {
        if timing.pendingCount > 0 {
            return "\(timing.status.rawValue.uppercased()) / \(timing.pendingCount) QUEUED"
        }
        return timing.status.rawValue.uppercased()
    }

    private func emptyBoard() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: "flag.checkered.2.crossed")
                    .font(.system(size: 26, weight: .regular))
                    .foregroundStyle(FoundryInk.copper)
                    .accessibilityHidden(true)
                Text(board == .workshop ? "First lap awaits" : "No shared times yet")
                    .font(FoundryInk.title(29))
                Text(emptyMessage)
                    .font(FoundryInk.body(15)).foregroundStyle(FoundryInk.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                NavigationLink {
                    FoundryTrackScreen()
                } label: {
                    FoundryActionLabel(name: "Open test track", symbol: "flag.checkered")
                }
                .buttonStyle(.plain).padding(.top, 5)
            }
        }
    }

    private var emptyMessage: String {
        if board == .workshop {
            return "Finish a timed run with your active build to record your first workshop result."
        }
        if timing.status == .offline {
            return "Your workshop keeps its own times offline. Shared results arrive when the timing link reconnects."
        }
        return "The fastest ten laps on each circuit appear here. Timed runs share the vehicle, circuit and lap time."
    }

    private func courseResults(_ course: String, entries: [FoundryLapEntry]) -> some View {
        let sorted = entries.sorted(by: FoundryLapEntry.faster)
        return VStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: course, detail: "\(sorted.count) \(sorted.count == 1 ? "lap" : "laps")")
            FoundryBlock {
                VStack(spacing: 0) {
                    ForEach(Array(sorted.enumerated()), id: \.element.id) { index, lap in
                        if index > 0 { Divider() }
                        resultRow(index + 1, lap: lap)
                    }
                }
            }
        }
    }

    private func resultRow(_ position: Int, lap: FoundryLapEntry) -> some View {
        HStack(spacing: 12) {
            Text(String(format: "%02d", position))
                .font(FoundryInk.mono(12))
                .foregroundStyle(position == 1 ? FoundryInk.copper : FoundryInk.secondary)
                .frame(minWidth: 26, alignment: .leading)
            Text(lap.carName).font(FoundryInk.body(14, .medium))
            Spacer(minLength: 4)
            Text(lap.clock).font(FoundryInk.mono(13))
        }
        .padding(.vertical, 11)
        .accessibilityElement(children: .combine)
    }
}
