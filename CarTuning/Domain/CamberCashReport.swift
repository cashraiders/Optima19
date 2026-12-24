import Foundation

enum CamberStatementRange: String, CaseIterable, Identifiable {
    case week = "7 days"
    case month = "30 days"
    case quarter = "90 days"
    var id: String { rawValue }
    var length: Int {
        switch self { case .week: 7; case .month: 30; case .quarter: 90 }
    }
}

struct CamberCashReport {
    let book: CamberCareerBook
    let range: CamberStatementRange
    let days: [CamberTradingDay]

    init(book: CamberCareerBook, range: CamberStatementRange, ending date: Date = Date(), calendar: Calendar = .current) {
        self.book = book
        self.range = range
        let today = calendar.startOfDay(for: date)
        let stored = Dictionary(grouping: book.days) { calendar.startOfDay(for: $0.id) }
        self.days = (0..<range.length).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return stored[day, default: []].reduce(into: CamberTradingDay(id: day)) { result, item in
                result.income += item.income
                result.costs += item.costs
                result.entries += item.entries
            }
        }
    }

    func income() -> Int { days.reduce(0) { $0 + $1.income } }
    func expenditure() -> Int { days.reduce(0) { $0 + $1.costs } }
    func netCashFlow() -> Int { income() - expenditure() }
    func transactionCount() -> Int { days.reduce(0) { $0 + $1.entries } }

    func busiestDay() -> CamberTradingDay? {
        days.filter { $0.entries > 0 }.max { $0.entries == $1.entries ? $0.id < $1.id : $0.entries < $1.entries }
    }

    func strongestDay() -> CamberTradingDay? {
        days.filter { $0.income > 0 }.max { $0.income < $1.income }
    }

    func largestExpenseDay() -> CamberTradingDay? {
        days.filter { $0.costs > 0 }.max { $0.costs < $1.costs }
    }

    func activeDays() -> Int { days.filter { $0.entries > 0 }.count }

    func averageTicket() -> Int {
        (income() + expenditure()) / max(1, transactionCount())
    }

    func columns() -> [CamberTradingDay] {
        let span: Int
        switch range { case .week: span = 1; case .month: span = 3; case .quarter: span = 7 }
        return stride(from: 0, to: days.count, by: span).map { start in
            let bucket = days[start..<min(start + span, days.count)]
            return bucket.reduce(into: CamberTradingDay(id: days[start].id)) { result, day in
                result.income += day.income
                result.costs += day.costs
                result.entries += day.entries
            }
        }
    }

    func lines(account: CamberCashAccount?, text: String, calendar: Calendar = .current) -> [CamberJournalLine] {
        guard let start = days.first?.id, let last = days.last?.id,
              let end = calendar.date(byAdding: .day, value: 1, to: last) else { return [] }
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return book.transactions.filter { line in
            line.date >= start && line.date < end && (account == nil || line.account == account) && line.matches(query)
        }
    }

    func accountsByVolume() -> [CamberCashAccount] {
        CamberCashAccount.allCases.filter { book.turnover($0) > 0 }.sorted {
            let lhs = book.turnover($0), rhs = book.turnover($1)
            return lhs == rhs ? $0.title < $1.title : lhs > rhs
        }
    }

    func peakVolume() -> Int {
        max(1, columns().map { max($0.income, $0.costs) }.max() ?? 0)
    }
}
