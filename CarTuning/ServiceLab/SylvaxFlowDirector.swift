import SwiftUI
import WebKit
import Network
import Foundation
import Combine

@MainActor
final class SylvaxFlowDirector: ObservableObject {
    @Published var activeSurface: SylvaxStageAxis = .sylvaxWarmupAxis
    @Published var connectivityWarning = false
    @Published var relayAxisURLString: String?
    @Published var isConsentVisible = false

    private let logger = NWPathMonitor()
    private let flow = DispatchQueue(label: "SylvaxFlowDirectorNetworkPathQueue")

    private var didResolveRemote: Bool = false

    init() {
        sylvaxObserveRemoteFlowNetworkPath()
        sylvaxBeginRemoteFlowSurfaceResolution()
    }

    private func sylvaxBeginRemoteFlowSurfaceResolution() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self else { return }

            if !self.didResolveRemote {
                self.activeSurface = .sylvaxCoreAxis
            }
        }
        Task { await sylvaxResolveRemoteFlowSurface() }
    }

    private func sylvaxResolveRemoteFlowSurface() async {
        if let url = await sylvaxFetchConfiguredRemoteBrowseURL() {
            didResolveRemote = true
            relayAxisURLString = url.absoluteString
            activeSurface = .sylvaxRelayAxis
        } else {
            activeSurface = .sylvaxCoreAxis
        }
        SylvaxPrefsRegistry.shared.isFirstLaunch = false
    }

    private func sylvaxObserveRemoteFlowNetworkPath() {
        logger.pathUpdateHandler = { [weak self] path in
            guard path.status == .unsatisfied else { return }
            DispatchQueue.main.async {
                self?.connectivityWarning = true
                self?.activeSurface = .sylvaxCoreAxis
            }
        }
        logger.start(queue: flow)
    }

    func sylvaxFetchConfiguredRemoteBrowseURL() async -> URL? {
        do {
            guard let configUrl = URL(string: try SylvaxCryptoForge.sylvaxOpenPlaintextStringFromBase64(
                SylvaxLockedEndpoint.encryptedEndpoint,
                key: SylvaxKeyRingSlot.derivedKey
            )) else {
                sylvaxFallbackRemoteFlowToContentSurface()
                return nil
            }

            var request = URLRequest(url: configUrl)
            request.timeoutInterval = TimeInterval.random(in: 9...12)

            let (data, _) = try await URLSession.shared.data(for: request)

            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: String],
                  let urlString = json["url"],
                  let url = URL(string: urlString) else {
                sylvaxFallbackRemoteFlowToContentSurface()
                return nil
            }

            var tempRequest = URLRequest(url: url)
            let (_, response) = try await URLSession.shared.data(for: tempRequest)
            if let finalURL = response.url,
               finalURL.absoluteString == SylvaxTrustPins.userTrust {
                sylvaxFallbackRemoteFlowToContentSurface()
                return nil
            }

            return url
        } catch {
            sylvaxFallbackRemoteFlowToContentSurface()
            return nil
        }
    }

    private func sylvaxFallbackRemoteFlowToContentSurface() {
        activeSurface = .sylvaxCoreAxis
    }

    deinit {
        logger.cancel()
    }
}
