import Foundation

enum CamberCashAccount: String, Codable, CaseIterable, Identifiable {
    case chassis, parts, facilities, trade, commissions, testing, racing, exhibitions, awards

    var id: String { rawValue }
    var title: String {
        switch self {
        case .chassis: "Vehicle purchases"
        case .parts: "Parts bench"
        case .facilities: "Workshop expansion"
        case .trade: "Vehicle sales"
        case .commissions: "Client handovers"
        case .testing: "Test sessions"
        case .racing: "Race purses"
        case .exhibitions: "Exhibition prizes"
        case .awards: "Program awards"
        }
    }
}

struct CamberJournalLine: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let account: CamberCashAccount
    let detail: String
    let amount: Int
    let balance: Int

    func matches(_ search: String) -> Bool {
        search.isEmpty || detail.localizedCaseInsensitiveContains(search) || account.title.localizedCaseInsensitiveContains(search)
    }
}

struct CamberTradingDay: Codable, Identifiable, Equatable {
    let id: Date
    var income = 0
    var costs = 0
    var entries = 0

    mutating func book(_ amount: Int) {
        income += max(0, amount)
        costs += max(0, -amount)
        entries += 1
    }
}

struct CamberCareerBook: Codable {
    let openingBalance: Int
    var claims: Set<String> = []
    var pinned: String?
    var counters: [String: Int] = [:]
    var discoveries: [String: Set<String>] = [:]
    var netByAccount: [String: Int] = [:]
    var transactions: [CamberJournalLine] = []
    var days: [CamberTradingDay] = []

    func count(_ key: String) -> Int { counters[key, default: 0] }

    mutating func increment(_ key: String, by amount: Int = 1) {
        counters[key, default: 0] += amount
    }

    mutating func keepPeak(_ key: String, _ amount: Int) {
        counters[key] = max(count(key), amount)
    }

    func items(_ key: String) -> Set<String> { discoveries[key] ?? [] }

    mutating func discover(_ key: String, _ value: String) {
        discoveries[key, default: []].insert(value)
    }

    func turnover(_ account: CamberCashAccount) -> Int {
        abs(netByAccount[account.rawValue] ?? 0)
    }

    func totalIncome() -> Int {
        netByAccount.values.filter { $0 > 0 }.reduce(0, +)
    }

    func totalCosts() -> Int {
        -netByAccount.values.filter { $0 < 0 }.reduce(0, +)
    }

    mutating func post(_ amount: Int, to account: CamberCashAccount, detail: String, balance: Int, at date: Date = Date()) {
        guard amount != 0 else { return }
        netByAccount[account.rawValue, default: 0] += amount
        let line = CamberJournalLine(id: UUID(), date: date, account: account, detail: detail, amount: amount, balance: balance)
        transactions.insert(line, at: 0)
        if transactions.count > 180 { transactions.removeLast(transactions.count - 180) }
        let day = Calendar.current.startOfDay(for: date)
        if let index = days.lastIndex(where: { $0.id == day }) {
            days[index].book(amount)
        } else {
            var bucket = CamberTradingDay(id: day)
            bucket.book(amount)
            days.append(bucket)
            days.sort { $0.id < $1.id }
            if days.count > 90 { days.removeFirst(days.count - 90) }
        }
        keepPeak("reserve", balance)
    }

    mutating func fitted(_ part: AlloyPart, project: AlloyProject, cost: Int) {
        if part.id.hasPrefix("factory-") {
            increment("restorations")
            return
        }
        increment("fits")
        discover("parts", part.id)
        discover("fitted-models", project.carID)
        if cost == 0 { increment("refits") }
        else { increment("parts-bought"); increment("supplier-savings", by: part.price - cost) }
        if project.isClient { increment("client-fits") }
        keepPeak("installed-on-build", project.installed.count)
    }

    mutating func handedOver(_ order: AlloyOrder, project: AlloyProject) {
        increment("handovers")
        discover("clients", order.client)
        discover("delivered-orders", order.id)
        discover("client-models", project.carID)
        increment("handover-" + order.requiredCategory.rawValue)
        keepPeak("largest-commission", order.reward)
        let stat = AlloyCatalog.stats(for: project).value(for: order.requiredCategory)
        keepPeak("brief-margin", stat - order.target)
        if stat == order.target { increment("exact-brief") }
    }

    mutating func finishedLap(_ track: AlloyCircuit, project: AlloyProject, race: AlloyRace?, result: AlloyRun) {
        increment("laps")
        increment("distance-m", by: Int((track.lengthKM * 1000).rounded()))
        increment("corners", by: track.corners)
        increment("shift-points", by: result.score)
        keepPeak("best-shift", result.score)
        keepPeak("pace-kph", Int((track.lengthKM * 3600 / result.time).rounded(.down)))
        discover("circuits", track.id)
        discover("timed-models", project.carID)
        let car = AlloyCatalog.car(for: project)
        discover("timed-styles", car.bodyStyle)
        if project.isClient { increment("client-tests") }
        if project.installed.isEmpty { increment("factory-laps") }
        if project.installed.count == AlloyCategory.allCases.count { increment("full-build-laps") }
        if result.score >= 85 {
            increment("clean-laps")
            increment("clean-streak")
            keepPeak("longest-clean-streak", count("clean-streak"))
        } else {
            counters["clean-streak"] = 0
        }
        if let best = project.bestLap[track.id], result.time < best {
            increment("improvements")
            keepPeak("biggest-gain-cs", Int(((best - result.time) * 100).rounded()))
        }
        if let race {
            increment("races")
            if result.won {
                discover("race-wins", race.id)
                discover("winning-circuits", track.id)
                discover("winning-models", project.carID)
                increment("victories")
                if result.score >= 85 { increment("clean-wins") }
            }
        } else { increment("practice") }
    }

    mutating func judged(_ show: AlloyShow, project: AlloyProject, score: Int, won: Bool) {
        increment("show-entries")
        keepPeak("jury-best", score)
        discover("shows-entered", show.id)
        discover("displayed-models", project.carID)
        if won {
            discover("show-awards", show.id)
            discover("show-disciplines", show.category.rawValue)
            discover("winning-exhibits", project.carID)
        }
    }
}
