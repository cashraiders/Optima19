import SwiftUI

struct CamberCashbookScreen: View {
    @EnvironmentObject private var garage: AlloyGarageStore
    @State private var range: CamberStatementRange = .week
    @State private var account: CamberCashAccount?
    @State private var query = ""
    @State private var detail: CamberJournalLine?
    @State private var selectedDay: Date?

    var body: some View {
        let report = CamberCashReport(book: garage.careerBook, range: range)
        FoundryPageFrame("Workshop accounts", "Cashbook") {
            balances(report)
            rangePicker()
            chart(report)
            tradingFigures(report)
            accounts(report)
            journal(report)
        }
        .sheet(item: $detail) { entry in transactionSheet(entry) }
    }

    private func balances(_ report: CamberCashReport) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                FoundryKicker("Available balance")
                Text(FoundryInk.money(garage.credits)).font(CamberType.italic(40))
                Divider()
                FoundryFactLine(label: "Balance when this cashbook opened", value: FoundryInk.money(report.book.openingBalance))
                FoundryFactLine(label: "Lifetime income", value: FoundryInk.money(report.book.totalIncome()))
                FoundryFactLine(label: "Lifetime expenditure", value: FoundryInk.money(report.book.totalCosts()))
            }
        }
    }

    private func rangePicker() -> some View {
        Picker("Statement period", selection: $range) {
            ForEach(CamberStatementRange.allCases) { item in Text(item.rawValue).tag(item) }
        }.pickerStyle(.segmented).onChange(of: range) { _, _ in selectedDay = nil }
    }

    private func chart(_ report: CamberCashReport) -> some View {
        let columns = report.columns()
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                FoundrySectionHead(name: "Cash flow", detail: range.rawValue)
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(columns) { day in
                        chartColumn(day, peak: report.peakVolume())
                    }
                }.frame(height: 76)
                chartLegend()
                if let day = columns.first(where: { $0.id == selectedDay }) {
                    Text("From " + dateLabel(day.id) + " · In " + FoundryInk.money(day.income) + " · Out " + FoundryInk.money(day.costs))
                        .font(.caption.monospacedDigit())
                }
                HStack {
                    FoundryMetric(title: "Income", value: FoundryInk.money(report.income()))
                    FoundryMetric(title: "Out", value: FoundryInk.money(report.expenditure()))
                    FoundryMetric(title: "Net", value: FoundryInk.money(report.netCashFlow()))
                }
            }
        }
    }

    private func chartColumn(_ day: CamberTradingDay, peak: Int) -> some View {
        Button {
            selectedDay = day.id
        } label: {
            HStack(alignment: .bottom, spacing: 1) {
                Rectangle().fill(FoundryInk.copper)
                    .frame(height: barHeight(day.income, peak: peak))
                Rectangle().fill(FoundryInk.ink)
                    .frame(height: barHeight(day.costs, peak: peak))
            }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .background(selectedDay == day.id ? CamberInk.amber.opacity(0.18) : .clear)
            .overlay(alignment: .bottom) { Rectangle().fill(CamberInk.hairline).frame(height: 1) }
            .contentShape(Rectangle())
        }.buttonStyle(.plain)
        .accessibilityLabel("From " + dateLabel(day.id))
        .accessibilityValue("Income \(day.income), expenditure \(day.costs)")
    }

    private func barHeight(_ total: Int, peak: Int) -> CGFloat {
        total == 0 ? 0 : max(2, 70 * CGFloat(total) / CGFloat(peak))
    }

    private func chartLegend() -> some View {
        HStack(spacing: 14) {
            Label { Text("Income") } icon: { Circle().fill(FoundryInk.copper).frame(width: 8, height: 8) }
            Label { Text("Expenditure") } icon: { Circle().fill(FoundryInk.ink).frame(width: 8, height: 8) }
        }.font(.caption).foregroundStyle(FoundryInk.secondary)
    }

    private func tradingFigures(_ report: CamberCashReport) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Trading summary")
                FoundryFactLine(label: "Active days", value: String(report.activeDays()))
                FoundryFactLine(label: "Transactions", value: String(report.transactionCount()))
                if let busy = report.busiestDay() {
                    FoundryFactLine(label: "Busiest day", value: dateLabel(busy.id) + " · \(busy.entries) entries")
                    FoundryFactLine(label: "Average transaction", value: FoundryInk.money(report.averageTicket()))
                }
                if let top = report.strongestDay() { FoundryFactLine(label: "Highest income day", value: dateLabel(top.id)) }
                if let top = report.largestExpenseDay() { FoundryFactLine(label: "Highest spend day", value: dateLabel(top.id)) }
            }
        }
    }

    private func accounts(_ report: CamberCashReport) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            FoundrySectionHead(name: "Account turnover", detail: "Lifetime")
            if report.accountsByVolume().isEmpty {
                FoundryEquipment.lowerCaption("Your first paid job, test session or purchase opens its account.")
            } else {
                FoundryBlock {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(report.accountsByVolume()) { item in
                            FoundryFactLine(label: item.title, value: FoundryInk.money(report.book.turnover(item)))
                        }
                    }
                }
            }
        }
    }

    private func journal(_ report: CamberCashReport) -> some View {
        let lines = report.lines(account: account, text: query)
        return LazyVStack(alignment: .leading, spacing: 9) {
            FoundrySectionHead(name: "Recent entries", detail: "\(lines.count) shown")
            Text("Search the latest 180 transactions.").font(.caption).foregroundStyle(FoundryInk.secondary)
            HStack {
                Image(systemName: "magnifyingglass")
                TextField("Find a transaction", text: $query).submitLabel(.search)
                accountPicker()
            }.padding(12).background(FoundryInk.paper, in: RoundedRectangle(cornerRadius: 12))
            if lines.isEmpty { FoundryEquipment.lowerCaption("No matching transactions in this period.") }
            ForEach(lines) { item in
                Button { detail = item } label: { entryRow(item) }.buttonStyle(.plain)
            }
        }
    }

    private func accountPicker() -> some View {
        Menu {
            Button("All accounts") { account = nil }
            ForEach(CamberCashAccount.allCases) { item in Button(item.title) { account = item } }
        } label: {
            Image(systemName: account == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                .frame(width: 36, height: 36)
        }.accessibilityLabel("Filter account").accessibilityValue(account?.title ?? "All accounts")
    }

    private func entryRow(_ item: CamberJournalLine) -> some View {
        FoundryBlock(inset: 12) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    FoundryKicker(item.account.title)
                    Text(item.detail).font(.subheadline.weight(.semibold)).lineLimit(2)
                }
                Spacer()
                Text(signedMoney(item.amount)).font(FoundryInk.mono(12))
            }
        }
    }

    private func transactionSheet(_ item: CamberJournalLine) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            FoundryKicker(item.account.title)
            Text(item.detail).font(FoundryInk.title(32))
            FoundryFactLine(label: "Recorded", value: dateLabel(item.date))
            FoundryFactLine(label: item.amount > 0 ? "Money in" : "Money out", value: signedMoney(item.amount))
            FoundryFactLine(label: "Resulting balance", value: FoundryInk.money(item.balance))
            Button { detail = nil } label: { FoundryActionLabel(name: "Close", symbol: "xmark") }
                .buttonStyle(.plain)
        }.padding(20).presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
    }

    private func signedMoney(_ amount: Int) -> String {
        (amount >= 0 ? "+" : "−") + FoundryInk.money(abs(amount))
    }

    private func dateLabel(_ date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day().locale(Locale(identifier: "en_US")))
    }
}
