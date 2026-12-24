import SwiftUI

enum FoundryEntryType: String, CaseIterable {
    case races = "Races"
    case exhibitions = "Exhibitions"
}

struct FoundryEventScreen: View {
    @EnvironmentObject private var store: AlloyGarageStore
    @State private var section: FoundryEntryType = .races
    @State private var selectedRace: AlloyRace?
    @State private var selectedShow: AlloyShow?
    @State private var query = ""

    var body: some View {
        FoundryPageFrame("Competition office", "Event calendar") {
            eventBanner()
            eventFilters()
            if section == .races { raceList() } else { exhibitionList() }
        }
        .fullScreenCover(item: $selectedRace) { race in
            if let circuit = circuit(for: race) {
                FoundryDriveScreen(circuit: circuit, race: race)
            }
        }
        .sheet(item: $selectedShow) { show in FoundryExhibitionEntry(show: show) }
    }

    private func eventBanner() -> some View {
        Color.clear.frame(height: 154)
            .overlay {
                GeometryReader { proxy in
                    Image("BayCircuit").resizable().scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height).clipped()
                }
            }
            .overlay(alignment: .bottomLeading) {
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            FoundryKicker("Registered vehicle", color: .white.opacity(0.82))
                            Text(store.activeProject.name).font(FoundryInk.title(25)).foregroundStyle(.white)
                        }
                        Spacer()
                        FoundryTag(text: "\(store.reputation) REP")
                    }.padding(14)
                }
            }.clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func eventFilters() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 7) {
                ForEach(FoundryEntryType.allCases, id: \.self) { value in
                    Button {
                        section = value
                        query = ""
                    } label: {
                        FoundryPanelChoice(name: value.rawValue, symbol: value == .races ? "flag.checkered" : "rosette", selected: value == section)
                    }.buttonStyle(.plain)
                        .accessibilityAddTraits(section == value ? .isSelected : [])
                }
            }
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(FoundryInk.secondary)
                TextField("Find an event", text: $query).submitLabel(.search)
            }.font(FoundryInk.body(14)).padding(12)
                .background(FoundryInk.paper, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func circuit(for race: AlloyRace) -> AlloyCircuit? {
        store.circuits.first { $0.id == race.circuitID }
    }

    private func isMatch(_ title: String) -> Bool {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return term.isEmpty || title.localizedCaseInsensitiveContains(term)
    }

    private func raceList() -> some View {
        let races = store.availableRaces.filter { isMatch($0.name) }
        return LazyVStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: "Race entries", detail: "\(races.count) available")
            if races.isEmpty { emptyCalendar() }
            ForEach(races) { race in raceCard(race) }
        }
    }

    private func raceCard(_ race: AlloyRace) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                cardHeading(race.name, overline: circuit(for: race)?.name ?? "Circuit race", symbol: "flag.checkered")
                if store.hasWon(race.id) { FoundryTag(text: "Previous winner") }
                FoundryEquipment.lowerCaption(race.detail)
                HStack {
                    FoundryMetric(title: "Time to beat", value: FoundryInk.seconds(race.targetTime))
                    FoundryMetric(title: "Prize", value: FoundryInk.money(store.eventPayout(race.id, purse: race.reward)))
                }
                Button { selectedRace = race } label: {
                    FoundryActionLabel(name: "Enter race", symbol: "flag.checkered", prominent: false)
                }.buttonStyle(.plain)
            }
        }
    }

    private func exhibitionList() -> some View {
        let shows = store.availableShows.filter { isMatch($0.name) }
        return LazyVStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: "Exhibition entries", detail: "\(shows.count) available")
            if shows.isEmpty { emptyCalendar() }
            ForEach(shows) { show in showCard(show) }
        }
    }

    private func showCard(_ show: AlloyShow) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                cardHeading(show.name, overline: show.category.title + " exhibition", symbol: "rosette")
                if store.hasWon(show.id) { FoundryTag(text: "Previous winner") }
                FoundryEquipment.lowerCaption(show.detail)
                HStack {
                    FoundryMetric(title: "Target score", value: String(show.targetStyle))
                    FoundryMetric(title: "Prize", value: FoundryInk.money(store.eventPayout(show.id, purse: show.reward)))
                }
                Button { selectedShow = show } label: {
                    FoundryActionLabel(name: "Exhibition entry", symbol: "arrow.up.right", prominent: false)
                }.buttonStyle(.plain)
            }
        }
    }

    private func emptyCalendar() -> some View {
        FoundryEquipment.lowerCaption(query.isEmpty ? "Complete client orders to unlock more events." : "No events match this search.")
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func cardHeading(_ title: String, overline: String, symbol: String) -> some View {
        HStack(alignment: .top, spacing: 11) {
            FoundryIconTile(symbol: symbol, dark: true)
            VStack(alignment: .leading, spacing: 3) {
                FoundryKicker(overline)
                Text(title).font(FoundryInk.title(24))
            }
        }
    }
}

struct FoundryExhibitionEntry: View {
    let show: AlloyShow
    @EnvironmentObject private var store: AlloyGarageStore
    @Environment(\.dismiss) private var dismiss
    @State private var result: AlloyRun?

    var body: some View {
        NavigationStack {
            FoundryPageFrame("Exhibition paddock", show.name) {
                if let result {
                    FoundryResultPanel(result: result)
                    Button { dismiss() } label: {
                        FoundryActionLabel(name: "Return to calendar", symbol: "arrow.turn.down.left")
                    }.buttonStyle(.plain)
                } else {
                    entryForm()
                    submitEntry()
                }
            }.toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }.presentationDragIndicator(.visible)
    }

    private func entryForm() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 13) {
                FoundryKicker("Judging brief")
                FoundryEquipment.lowerCaption(show.detail)
                Divider()
                FoundryFactLine(label: "Entrant", value: store.activeProject.name)
                FoundryFactLine(label: "Featured category", value: show.category.title)
                FoundryFactLine(label: "Target score", value: String(show.targetStyle))
                if store.hasWon(show.id) {
                    FoundryEquipment.lowerCaption("Improve your previous winning score to earn another prize.")
                }
                FoundryFactLine(label: "Prize", value: FoundryInk.money(store.eventPayout(show.id, purse: show.reward)))
                FoundryEquipment.statRow(store.stats(for: store.activeProject))
            }
        }
    }

    private func submitEntry() -> some View {
        Button {
            result = store.enterShow(show)
            CamberFeedback.tick()
        } label: {
            FoundryActionLabel(name: "Present build to judges", symbol: "rosette")
        }.buttonStyle(.plain)
    }
}
