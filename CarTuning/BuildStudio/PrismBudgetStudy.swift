import SwiftUI

struct PrismBudgetLab: View {
    let request: PrismRequest
    let apply: (PrismDraft, Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var cases: [PrismBudgetCase] = []
    @State private var loading = false
    @State private var done = false

    var body: some View {
        PrismModal(eyebrow: "Budget sensitivity", title: "Budget trials") {
            assumptions()
            runAction()
            results()
        }.task(id: loading) { if loading { await calculate() } }
    }

    private func assumptions() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: request.focus.rawValue)
                FoundryEquipment.lowerCaption("Search the same specification brief at different spending limits. Locked parts carry across every trial.")
                FoundryFactLine(label: "Current limit", value: FoundryInk.money(request.ceiling()))
                FoundryFactLine(label: "Locked systems", value: request.locked.isEmpty ? "None" : request.locked.map(\.title).sorted().joined(separator: ", "))
            }
        }
    }

    private func runAction() -> some View {
        Button {
            if loading { loading = false }
            else { cases = []; done = false; loading = true }
        } label: {
            FoundryActionLabel(name: loading ? "Stop trials" : done ? "Run trials again" : "Run budget trials",
                               symbol: loading ? "stop" : "chart.line.uptrend.xyaxis")
        }.buttonStyle(.plain)
    }

    private func calculate() async {
        let sweep = PrismBudgetSweep(request: request)
        for limit in sweep.limits() {
            if Task.isCancelled { return }
            let value = await sweep.evaluate(limit)
            guard !Task.isCancelled else { return }
            cases.append(value)
        }
        done = true
        loading = false
    }

    private func results() -> some View {
        VStack(spacing: 10) {
            if loading { ProgressView("Calculating specifications…").font(FoundryInk.body(14)) }
            ForEach(Array(cases.enumerated()), id: \.element.id) { index, item in
                trialCard(item, previous: index > 0 ? cases[index - 1] : nil)
            }
        }
    }

    private func trialCard(_ item: PrismBudgetCase, previous: PrismBudgetCase?) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: FoundryInk.money(item.cap) + " limit")
                if let draft = item.plan {
                    FoundryEquipment.statRow(request.bench.stats(draft))
                    trialCosts(item)
                    if let brief = request.brief { FoundryFactLine(label: "Brief inspection", value: item.passes(brief) ? "Pass" : "Incomplete") }
                    let summary = item.changedSystems(from: previous)
                    if !summary.isEmpty { FoundryEquipment.lowerCaption(summary) }
                    useAction(draft, limit: item.cap)
                } else { FoundryEquipment.lowerCaption("The locked systems exceed this spending limit.") }
            }
        }
    }

    private func trialCosts(_ item: PrismBudgetCase) -> some View {
        VStack(spacing: 6) {
            if let invoice = item.invoice() { FoundryFactLine(label: "Invoice", value: FoundryInk.money(invoice)) }
            if let remainder = item.remaining() { FoundryFactLine(label: "Budget left", value: FoundryInk.money(remainder)) }
            if let efficiency = item.efficiency() { FoundryFactLine(label: "Focus gain per 1,000 cr", value: String(format: "%.2f", efficiency)) }
        }
    }

    private func useAction(_ plan: PrismDraft, limit: Int) -> some View {
        Button { apply(plan, limit); dismiss() } label: {
            FoundryActionLabel(name: "Use this plan and budget", symbol: "checkmark", prominent: false)
        }.buttonStyle(.plain).disabled(loading)
    }
}
