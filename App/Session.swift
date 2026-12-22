import SwiftUI
import WebKit

@MainActor
final class Session: NSObject, ObservableObject, WKNavigationDelegate {
    let web: WKWebView
    @Published var busy = false
    @Published var error: String?
    @Published var started = false
    @Published var chat = false
    @Published var compact = true
    @Published var resetting = false
    static let home = URL(string: "https://web.whatsapp.com/")!

    override init() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.limitsNavigationsToAppBoundDomains = true
        config.defaultWebpagePreferences.preferredContentMode = .desktop
        config.allowsInlineMediaPlayback = true
        let script = Bundle.main.url(forResource: "Theme", withExtension: "js")!
        let source = try! String(contentsOf: script, encoding: .utf8)
        config.userContentController.addUserScript(WKUserScript(source: source, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        web = WKWebView(frame: .zero, configuration: config)
        super.init()
        web.navigationDelegate = self
        web.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.0 Safari/605.1.15"
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.isInspectable = false
    }

    func open() {
        guard !resetting else { return }
        error = nil
        started = true
        busy = true
        chat = false
        web.load(URLRequest(url: Self.home))
    }

    func updateLayout() {
        web.evaluateJavaScript("window.atlasLayout?.(\(compact),\(chat))", completionHandler: nil)
    }

    func clear() {
        resetting = true
        web.stopLoading()
        web.loadHTMLString("", baseURL: nil)
        started = false
        error = nil
        busy = false
        let store = web.configuration.websiteDataStore
        store.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast) { [weak self] in
            Task { @MainActor in self?.resetting = false }
        }
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url, action.targetFrame != nil else {
            decisionHandler(.cancel)
            return
        }
        if url.absoluteString == "about:blank" || action.targetFrame?.isMainFrame == false {
            decisionHandler(.allow)
            return
        }
        let allowed = url.scheme == "https" && url.host?.lowercased() == "web.whatsapp.com" &&
                      (url.port == nil || url.port == 443) && url.user == nil && url.password == nil
        if !allowed && action.navigationType != .linkActivated && started {
            busy = false
            error = "WhatsApp redirected outside web.whatsapp.com. Linking may be unavailable on this device."
        }
        decisionHandler(allowed ? .allow : .cancel)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        busy = false
        updateLayout()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError e: Error) {
        failed(e)
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError e: Error) {
        failed(e)
    }
    private func failed(_ e: Error) {
        guard started, (e as NSError).code != NSURLErrorCancelled else { return }
        busy = false
        error = "Couldn’t open WhatsApp Web. Check your connection and retry."
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        if started { busy = false; error = "The web session stopped. Reload to reconnect." }
    }
}

struct WebPane: UIViewRepresentable {
    let session: Session
    func makeUIView(context: Context) -> WKWebView { session.web }
    func updateUIView(_ view: WKWebView, context: Context) {}
}
