import SwiftUI

enum CamberProgramDestination {
    case school, lab, studio, objectives, cashbook, telemetry

    @ViewBuilder func screen() -> some View {
        Group {
            switch self {
            case .school: CamberRallySchoolScreen()
            case .lab: CamberServiceLabScreen()
            case .studio: CamberBuildStudioScreen()
            case .objectives: CamberAwardsScreen()
            case .cashbook: CamberCashbookScreen()
            case .telemetry: CamberTelemetryDesk()
            }
        }
        .toolbar(.visible, for: .navigationBar)
    }
}

struct CamberCareerHubScreen: View {
    @EnvironmentObject private var garage: AlloyGarageStore

    var body: some View {
        FoundryPageFrame("Workshop programs", "Career") {
            schoolBanner()
            workbenches()
            careerOffice()
            if let id = garage.careerBook.pinned, let objective = CamberObjectiveBook.byID[id] {
                pinnedCard(objective)
            }
        }
    }

    private func schoolBanner() -> some View {
        NavigationLink {
            CamberProgramDestination.school.screen()
        } label: {
            ZStack(alignment: .bottomLeading) {
                GeometryReader { geo in
                    Image("BayCircuit").resizable().scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height).clipped()
                }
                LinearGradient(colors: [.clear, .black.opacity(0.82)], startPoint: .top, endPoint: .bottom)
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        CamberLabel("Closed-course training", CamberInk.amber)
                        Text("Rally school").font(CamberType.italic(36)).foregroundStyle(.white)
                    }
                    Spacer()
                    CamberSquareAction()
                }.padding(16)
            }.frame(height: 154).clipShape(RoundedRectangle(cornerRadius: 16))
        }.buttonStyle(.plain)
        .accessibilityLabel("Rally school").accessibilityIdentifier("career.school")
    }

    private func workbenches() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: "Technical programs")
            HStack(alignment: .top, spacing: 10) {
                benchLink("Service lab", detail: "Diagnose and verify", symbol: "waveform.path.ecg", target: .lab, dark: false)
                benchLink("Build studio", detail: "Plan and compare", symbol: "slider.horizontal.3", target: .studio, dark: true)
            }
        }
    }

    private func benchLink(_ title: String, detail: String, symbol: String, target: CamberProgramDestination, dark: Bool) -> some View {
        NavigationLink {
            target.screen()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: symbol).font(.system(size: 23, weight: .medium))
                    Spacer()
                    Image(systemName: "arrow.up.right").font(.caption)
                }
                Text(title).font(CamberType.display(27))
                Text(detail).font(.subheadline)
            }.padding(13).frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
            .foregroundStyle(dark ? .white : CamberInk.black)
            .background(dark ? CamberInk.graphite : CamberInk.amber.opacity(0.46), in: RoundedRectangle(cornerRadius: 14))
        }.buttonStyle(.plain).accessibilityLabel(title)
        .accessibilityIdentifier(dark ? "career.studio" : "career.lab")
    }

    private func careerOffice() -> some View {
        let claims = CamberObjectiveBook.all.filter { garage.careerBook.claims.contains($0.claimKey) }.count
        return VStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: "Career office")
            FoundryBlock(inset: 0) {
                VStack(spacing: 0) {
                    officeLink("Career objectives", detail: "\(claims) of \(CamberObjectiveBook.all.count) awarded", symbol: "rosette", target: .objectives)
                    Divider().padding(.leading, 60)
                    officeLink("Lap notebook", detail: "Compare timed runs and shift traces", symbol: "chart.xyaxis.line", target: .telemetry)
                    Divider().padding(.leading, 60)
                    officeLink("Cashbook", detail: "Income, purchases and trading history", symbol: "book.closed", target: .cashbook)
                }
            }
        }
    }

    private func officeLink(_ name: String, detail: String, symbol: String, target: CamberProgramDestination) -> some View {
        NavigationLink {
            target.screen()
        } label: {
            HStack(spacing: 12) {
                FoundryIconTile(symbol: symbol)
                VStack(alignment: .leading, spacing: 4) {
                    Text(name).font(.headline)
                    Text(detail).font(.caption).foregroundStyle(FoundryInk.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption)
            }.padding(12).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(name)
    }

    private func pinnedCard(_ goal: CamberCareerObjective) -> some View {
        NavigationLink {
            CamberAwardDetail(objective: goal).toolbar(.visible, for: .navigationBar)
        } label: {
            FoundryBlock {
                VStack(alignment: .leading, spacing: 6) {
                    FoundryKicker("Pinned objective", color: FoundryInk.copper)
                    CamberObjectiveRow(report: garage.careerReport(for: goal))
                }
            }
        }.buttonStyle(.plain)
    }
}
