import StoreKit
import SwiftUI

enum CamberPublicLinks {
    static let privacyPolicy = URL(string: "https://www.google.com/")!
}

struct CamberWorkshopSettings: View {
    @EnvironmentObject private var garage: AlloyGarageStore
    @Environment(\.requestReview) private var requestReview
    @AppStorage("camber.haptics") private var haptics = true
    @State private var guide = false

    var body: some View {
        FoundryPageFrame("Workshop office", "Settings") {
            profile()
            VStack(alignment: .leading, spacing: 8) {
                CamberLabel("Preferences")
                Toggle(isOn: $haptics) {
                    settingLabel("Haptic feedback", "waveform.path")
                }
                .padding(.horizontal, 14).frame(minHeight: 56)
                .tint(CamberInk.copper)
                .modifier(CamberSurface(radius: 13))
                .onChange(of: haptics) { _, value in if value { CamberFeedback.tick() } }
            }
            VStack(alignment: .leading, spacing: 8) {
                CamberLabel("Guide & support")
                VStack(spacing: 0) {
                    Button {
                        guide = true
                    } label: {
                        actionRow("Workshop guide", "book", chevron: "arrow.up.right")
                    }
                    Divider().padding(.leading, 50)
                    Button {
                        requestReview()
                    } label: {
                        actionRow("Rate App", "star", chevron: "chevron.right")
                    }
                    .accessibilityIdentifier("camber.rate")
                    Divider().padding(.leading, 50)
                    Link(destination: CamberPublicLinks.privacyPolicy) {
                        actionRow("Privacy policy", "lock.shield", chevron: "arrow.up.right")
                    }
                }.buttonStyle(.plain).modifier(CamberSurface(radius: 13))
            }
            HStack {
                CamberWordmark().scaleEffect(0.72, anchor: .leading)
                Spacer()
                CamberLabel(
                    "Version "
                        + (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
                            ?? "1.0"),
                    size: 9)
            }.padding(.top, 5)
        }
        .fullScreenCover(isPresented: $guide) {
            CamberWorkshopGuide { guide = false }.preferredColorScheme(.light)
        }
    }

    private func profile() -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(CamberInk.amber)
                CamberSpeedmark().fill(CamberInk.black).frame(width: 30, height: 17)
            }.frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: 3) {
                CamberLabel("Workshop level " + String(garage.workshopLevel), size: 9)
                Text("Independent atelier").font(CamberType.display(25))
            }
            Spacer(minLength: 0)
        }.padding(15).modifier(CamberSurface(radius: 14))
    }

    private func settingLabel(_ title: String, _ symbol: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: symbol).frame(width: 23).accessibilityHidden(true)
            Text(title).font(.system(size: 15, weight: .medium))
        }
    }

    private func actionRow(_ title: String, _ symbol: String, chevron: String) -> some View {
        HStack {
            settingLabel(title, symbol)
            Spacer()
            Image(systemName: chevron).font(.system(size: 12, weight: .medium)).foregroundStyle(CamberInk.dim)
        }
        .padding(.horizontal, 14).frame(minHeight: 54).contentShape(Rectangle())
    }
}
