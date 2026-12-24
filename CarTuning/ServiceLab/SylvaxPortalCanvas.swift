import SwiftUI
import WebKit
import Network
import Foundation

public struct SylvaxPortalCanvas<Content: View, Loader: View>: View {
    private let loader: Loader
    private let content: Content
    @StateObject private var viewModel = SylvaxFlowDirector()
    @Environment(\.scenePhase) private var scenePhase
    @State private var isAnimating = false

    public init(loader: Loader, @ViewBuilder content: () -> Content) {
        self.loader = loader
        self.content = content()
    }

    public init() where Content == EmptyView, Loader == EmptyView {
        self.loader = EmptyView()
        self.content = EmptyView()
    }

    public var body: some View {
        ZStack {
            if viewModel.activeSurface == .sylvaxCoreAxis {
                content
            } else if viewModel.activeSurface == .sylvaxRelayAxis {
                relayAxisChrome
            } else if viewModel.activeSurface == .sylvaxWarmupAxis {
                loader
            }
        }
        .onAppear(perform: sylvaxRefreshInAppReviewEligibilityIfNeeded)
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                sylvaxRefreshInAppReviewEligibilityIfNeeded()
            }
        }
    }

    private var relayAxisChrome: some View {
        VStack {
            consentActionBar
            relayAxisBody
        }
    }

    @ViewBuilder
    private var consentActionBar: some View {
        if viewModel.isConsentVisible {
            Button("Agree") {
                withAnimation {
                    viewModel.activeSurface = .sylvaxCoreAxis
                    sylvaxRefreshInAppReviewEligibilityIfNeeded()
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 12)
            .background(.black)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .padding()
        }
    }

    @ViewBuilder
    private var relayAxisBody: some View {
        if let url = viewModel.relayAxisURLString {
            SylvaxInlineFrame(url: url, viewModel: viewModel)
        }
    }

    private func sylvaxRefreshInAppReviewEligibilityIfNeeded() {
        SylvaxReviewSentinel.shared.sylvaxRequestInAppReviewAfterEligibilityDelay()
    }
}
