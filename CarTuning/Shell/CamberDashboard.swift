import SwiftUI

enum CamberRoute: Hashable {
    case section(FoundryDestination)
    case timing
    case settings
}

struct CamberWorkshopDesk: View {
    @EnvironmentObject private var garage: AlloyGarageStore
    let route: (CamberRoute) -> Void

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    masthead()
                    heading()
                    activeBay(height: min(250, max(193, geo.size.width * 0.53)))
                    stationSection()
                    orderSection()
                    facilityLinks()
                }
                .padding(.horizontal, 19).padding(.bottom, 24)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
        .background(CamberInk.canvas.ignoresSafeArea())
        .foregroundStyle(CamberInk.black)
        .buttonStyle(.plain)
        .toolbar(.hidden, for: .navigationBar)
    }

    private func masthead() -> some View {
        VStack(spacing: 7) {
            HStack {
                CamberWordmark()
                Spacer()
                Button {
                    route(.settings)
                } label: {
                    Image(systemName: "gearshape").font(.system(size: 17, weight: .medium))
                        .frame(width: 35, height: 35).modifier(CamberSurface(radius: 11))
                        .frame(width: 44, height: 44, alignment: .trailing)
                }
                .accessibilityLabel("Settings").accessibilityIdentifier("camber.settings")
            }
            Rectangle().fill(CamberInk.hairline).frame(height: 1)
        }
    }

    private func heading() -> some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Rectangle().fill(CamberInk.amber).frame(width: 18, height: 3)
                    CamberLabel(String(format: "Atelier level %02d", garage.workshopLevel), size: 9)
                }
                Text("Workshop").font(CamberType.display(48)).tracking(-1.6).accessibilityAddTraits(.isHeader)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                CamberLabel("Balance", size: 9)
                HStack(spacing: 5) {
                    Image(systemName: "creditcard.fill").font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(CamberInk.copper)
                    Text(FoundryInk.money(garage.credits)).font(CamberType.mono(15)).fontWeight(.bold)
                }
            }.padding(.bottom, 5)
        }.padding(.top, 14).padding(.bottom, 13)
    }

    private func activeBay(height: CGFloat) -> some View {
        let project = garage.activeProject
        let car = garage.car(for: project)
        return Button {
            route(.section(.tuning))
        } label: {
            ZStack(alignment: .bottomLeading) {
                CamberProjectArt(project: project)
                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.20), location: 0),
                        .init(color: .clear, location: 0.33),
                        .init(color: .clear, location: 0.65),
                        .init(color: .black.opacity(0.83), location: 1),
                    ],
                    startPoint: .top, endPoint: .bottom)
                VStack(alignment: .leading) {
                    HStack(spacing: 6) {
                        Circle().fill(CamberInk.amber).frame(width: 6, height: 6)
                        CamberLabel(project.isClient ? "Client build" : "Active build", .white, size: 9)
                    }
                    .padding(.horizontal, 9).padding(.vertical, 6)
                    .background(.black.opacity(0.52), in: Capsule())
                    Spacer()
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 0) {
                            CamberLabel("\(String(car.year))  /  \(car.bodyStyle)", .white.opacity(0.83), size: 9)
                            Text(project.name).font(CamberType.italic(34)).tracking(-0.55).lineLimit(1)
                                .minimumScaleFactor(0.7).foregroundStyle(.white)
                        }
                        Spacer(minLength: 4)
                        CamberSquareAction(size: 36)
                    }
                }.padding(14)
            }
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.14), radius: 6, y: 3)
        }.accessibilityLabel("Open tuning bay for \(project.name)").accessibilityIdentifier("camber.activeBuild")
    }

    private func stationSection() -> some View {
        VStack(alignment: .leading, spacing: 9) {
            sectionTitle("Workstations")
            HStack(spacing: 11) {
                stationCard(track: false)
                stationCard(track: true)
            }
        }.padding(.top, 17)
    }

    private func stationCard(track: Bool) -> some View {
        Button {
            route(.section(track ? .track : .tuning))
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    CamberLabel(
                        track ? "Performance" : "Parts & paint", track ? .white.opacity(0.72) : CamberInk.dim,
                        size: 8)
                    Spacer()
                    Image(systemName: "arrow.up.right").font(.system(size: 11, weight: .semibold))
                }
                ZStack {
                    CamberDotGrid(dark: track)
                    if track { CamberTrackPlate() } else { CamberTurboPlate() }
                }.frame(height: 62)
                Text(track ? "Test track" : "Tuning bay").font(CamberType.display(25))
                    .tracking(-0.25)
            }
            .padding(.horizontal, 13).padding(.vertical, 10)
            .foregroundStyle(track ? .white : CamberInk.black)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        track
                            ? AnyShapeStyle(CamberInk.graphite)
                            : AnyShapeStyle(
                                LinearGradient(
                                    colors: [
                                        Color(red: 1, green: 0.91, blue: 0.69),
                                        Color(red: 1, green: 0.84, blue: 0.53),
                                    ], startPoint: .topLeading, endPoint: .bottomTrailing))
                    )
                    .shadow(color: .black.opacity(0.05), radius: 3, y: 2)
            }
        }.accessibilityLabel(track ? "Test track" : "Tuning bay")
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(CamberType.display(27)).tracking(-0.4).accessibilityAddTraits(.isHeader)
    }

    private func orderSection() -> some View {
        VStack(spacing: 9) {
            HStack {
                sectionTitle("Client desk")
                Spacer()
                Button {
                    route(.section(.contracts))
                } label: {
                    HStack(spacing: 5) {
                        Text("All orders")
                        Image(systemName: "arrow.right")
                    }
                    .font(.system(size: 12, weight: .semibold)).foregroundStyle(CamberInk.dim)
                    .padding(.vertical, 8)
                }
            }
            if let order = garage.activeOrder ?? garage.availableOrders.first {
                Button {
                    route(.section(.contracts))
                } label: {
                    HStack(spacing: 11) {
                        Image(systemName: "list.clipboard").font(.system(size: 21, weight: .medium))
                            .frame(width: 43, height: 43)
                            .background(CamberInk.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 9))
                        VStack(alignment: .leading, spacing: 3) {
                            CamberLabel(
                                garage.activeOrder == nil ? "Open commission" : "In progress", CamberInk.copper,
                                size: 8)
                            Text(order.name).font(CamberType.display(21)).lineLimit(2)
                        }
                        Spacer(minLength: 3)
                        Text(FoundryInk.money(order.reward)).font(CamberType.mono(12))
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(CamberInk.dim)
                    }
                    .padding(12).modifier(CamberSurface(radius: 13))
                }.accessibilityIdentifier("camber.firstOrder")
            } else {
                Text("Every commission has been delivered. Your projects and events are open.")
                    .font(.subheadline).foregroundStyle(CamberInk.dim).frame(
                        maxWidth: .infinity, alignment: .leading)
            }
        }.padding(.top, 16)
    }

    private func facilityLinks() -> some View {
        VStack(alignment: .leading, spacing: 9) {
            sectionTitle("Workshop office")
            VStack(spacing: 0) {
                officeRow("Workshop upgrades", "wrench.and.screwdriver", route: .section(.workshop))
                Divider().padding(.leading, 50)
                officeRow("Timing tower", "antenna.radiowaves.left.and.right", route: .timing)
            }.modifier(CamberSurface(radius: 13))
        }.padding(.top, 18)
    }

    private func officeRow(_ name: String, _ symbol: String, route target: CamberRoute) -> some View {
        Button {
            route(target)
        } label: {
            HStack(spacing: 13) {
                Image(systemName: symbol).frame(width: 23)
                Text(name).font(.system(size: 15, weight: .medium))
                Spacer()
                Image(systemName: "chevron.right").font(.caption)
            }.padding(.horizontal, 14).frame(minHeight: 49).contentShape(Rectangle())
        }
    }
}
