import SwiftUI

enum CamberTab: String, CaseIterable {
    case workshop, garage, track, events, career

    var icon: String {
        switch self {
        case .workshop: "square.grid.2x2"
        case .garage: "car.side"
        case .track: "flag.checkered"
        case .events: "trophy"
        case .career: "rosette"
        }
    }

    var page: FoundryDestination? {
        switch self {
        case .workshop, .career: nil
        case .garage: .garage
        case .track: .track
        case .events: .events
        }
    }
}

struct CamberAtelierRoot: View {
    @AppStorage("camber.guide.seen") private var guideSeen = false
    @State private var ignition = true
    @State private var tab = CamberTab.workshop
    @State private var path: [CamberRoute] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if !guideSeen {
                CamberWorkshopGuide { guideSeen = true }
            } else {
                workspace()
            }
        }
        .task {
            guard ignition else { return }
            try? await Task.sleep(for: .milliseconds(880))
            guard !Task.isCancelled else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { ignition = false }
        }
    }

    private func workspace() -> some View {
        NavigationStack(path: $path) {
            Group {
                if tab == .career {
                    CamberCareerHubScreen().toolbar(.hidden, for: .navigationBar)
                } else if let page = tab.page {
                    FoundryGameplayPage(destination: page)
                        .toolbar(.hidden, for: .navigationBar)
                } else {
                    CamberWorkshopDesk(route: push)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { tabRail() }
            .navigationTitle(tab.rawValue.capitalized)
            .navigationDestination(for: CamberRoute.self) { target in
                switch target {
                case .section(let section):
                    FoundryGameplayPage(destination: section)
                        .toolbar(.visible, for: .navigationBar)
                case .timing: FoundryTimingBoard().toolbar(.visible, for: .navigationBar)
                case .settings: CamberWorkshopSettings().toolbar(.visible, for: .navigationBar)
                }
            }
        }
    }

    private func tabRail() -> some View {
        HStack(spacing: 2) {
            ForEach(CamberTab.allCases, id: \.self) { item in
                Button {
                    select(item)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 17, weight: tab == item ? .bold : .medium))
                            .frame(width: 39, height: 23)
                            .background {
                                if tab == item {
                                    Capsule().fill(CamberInk.amber)
                                }
                            }
                        Text(item.rawValue.capitalized)
                            .font(.system(size: 10, weight: tab == item ? .bold : .medium))
                    }
                    .foregroundStyle(tab == item ? CamberInk.black : CamberInk.dim)
                    .frame(maxWidth: .infinity).frame(minHeight: 47)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(tab == item ? .isSelected : [])
                .accessibilityIdentifier("camber.tab." + item.rawValue)
            }
        }
        .padding(.horizontal, 12).padding(.top, 5).padding(.bottom, 1)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .overlay(alignment: .top) { Rectangle().fill(CamberInk.hairline).frame(height: 0.6) }
    }

    private func select(_ item: CamberTab) {
        guard tab != item else { return }
        CamberFeedback.tick()
        tab = item
    }

    private func push(_ target: CamberRoute) {
        CamberFeedback.tick()
        path.append(target)
    }
}
