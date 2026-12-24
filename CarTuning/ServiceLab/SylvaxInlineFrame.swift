import SwiftUI
@preconcurrency import WebKit

struct SylvaxInlineFrame: UIViewRepresentable {
    let url: String
    let viewModel: SylvaxFlowDirector
    private let frameAgentToken = sylvaxMakeInlineFrameUserAgentString()

    func makeUIView(context: Context) -> WKWebView {
        let frameView = WKWebView(
            frame: .zero,
            configuration: sylvaxBuildInlineFrameKitConfiguration()
        )
        sylvaxApplyInlineFrame(frameView, coordinator: context.coordinator)
        sylvaxLoadInlineFrameRequestIfValid(frameView)

        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(
            context.coordinator,
            action: #selector(SylvaxInlineFramePilot.sylvaxPerformInlineFramePullToRefresh(_:)),
            for: .valueChanged
        )
        refreshControl.tintColor = .black
        frameView.scrollView.refreshControl = refreshControl

        return frameView
    }

    func updateUIView(_ frameView: WKWebView, context: Context) {}

    func makeCoordinator() -> SylvaxInlineFramePilot {
        SylvaxInlineFramePilot(self)
    }

    func sylvaxReloadInlineFramePage(_ frameView: WKWebView) {
        frameView.reload()
    }

    private func sylvaxBuildInlineFrameKitConfiguration() -> WKWebViewConfiguration {
        let configuration = WKWebViewConfiguration()
        let prefs = WKWebpagePreferences()
        prefs.allowsContentJavaScript = true
        configuration.defaultWebpagePreferences = prefs
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.allowsAirPlayForMediaPlayback = true
        configuration.allowsPictureInPictureMediaPlayback = true
        return configuration
    }

    private func sylvaxApplyInlineFrame(_ frameView: WKWebView, coordinator: SylvaxInlineFramePilot) {
        frameView.navigationDelegate = coordinator
        frameView.customUserAgent = frameAgentToken
        frameView.allowsBackForwardNavigationGestures = true
        frameView.scrollView.showsHorizontalScrollIndicator = false
    }

    private func sylvaxLoadInlineFrameRequestIfValid(_ frameView: WKWebView) {
        guard let url = URL(string: url) else { return }
        frameView.load(URLRequest(url: url))
    }
}

final class SylvaxInlineFramePilot: NSObject, WKNavigationDelegate {
    let inlineFrame: SylvaxInlineFrame

    init(_ container: SylvaxInlineFrame) {
        self.inlineFrame = container
    }

    @objc func sylvaxPerformInlineFramePullToRefresh(_ sender: UIRefreshControl) {
        if let frameView = sender.sylvaxFirstSuperview(matching: WKWebView.self) {
            inlineFrame.sylvaxReloadInlineFramePage(frameView)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            sender.endRefreshing()
        }
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        navigationAction.request.url.map(sylvaxNoteInlineFrameDestinationIfNeeded)
        decisionHandler(sylvaxInlineFrameNavigationPolicy(navigationAction))
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        SylvaxReviewSentinel.shared.sylvaxRequestInAppReviewAfterEligibilityDelay()
    }

    private func sylvaxNoteInlineFrameDestinationIfNeeded(_ url: URL) {
        sylvaxPersistInlineFrameNavigationURLSnapshot()
    }

    private func sylvaxPersistInlineFrameNavigationURLSnapshot() {
        SylvaxPrefsRegistry.shared.text = inlineFrame.viewModel.isConsentVisible ? "" : inlineFrame.url
    }

    private func sylvaxInlineFrameNavigationPolicy(_ navigationAction: WKNavigationAction) -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url, let scheme = url.scheme else {
            return .allow
        }

        let externalSchemes = ["tel", "mailto", "tg", "phonepe", "paytmmp"]
        if externalSchemes.contains(scheme) {
            UIApplication.shared.open(url)
            return .cancel
        }
        return .allow
    }
}

private func sylvaxMakeInlineFrameUserAgentString() -> String {
    let device = UIDevice.current
    let osVersion = device.systemVersion.replacingOccurrences(of: ".", with: "_")

    return """
    Mozilla/5.0 (\(device.model); CPU \(device.model) OS \(osVersion) like Mac OS X) \
    AppleWebKit/605.1.15 (KHTML, like Gecko) Version/\(device.systemVersion) Mobile/15E148 Safari/604.1
    """
}
