import SwiftUI
import WebKit

struct ContentView: View {
    var body: some View {
        TabView {
            NetMirrorWebView()
                .tabItem { Label("Browse", systemImage: "play.rectangle") }

            LibraryView()
                .tabItem { Label("My videos", systemImage: "film.stack") }
        }
        .tint(.red)
    }
}

private struct NetMirrorWebView: UIViewRepresentable {
    private let homeURL = URL(string: "https://netmirror.app")!

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.load(URLRequest(url: homeURL, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 30))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        func webView(_ webView: WKWebView,
                     createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction,
                     windowFeatures: WKWindowFeatures) -> WKWebView? {
            guard navigationAction.targetFrame == nil,
                  let url = navigationAction.request.url else { return nil }
            webView.load(URLRequest(url: url))
            return nil
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            showConnectionMessage(in: webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            showConnectionMessage(in: webView)
        }

        private func showConnectionMessage(in webView: WKWebView) {
            let html = """
            <!doctype html><html><head><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">
            <style>body{margin:0;background:#090a0d;color:#f4f4f5;font:16px -apple-system,BlinkMacSystemFont,sans-serif;display:grid;place-items:center;height:100vh;text-align:center}main{max-width:320px;padding:24px}p{color:#a1a1aa}button{border:0;border-radius:12px;background:#e11d48;color:white;font-weight:700;padding:12px 20px;font-size:16px}</style></head>
            <body><main><h2>NetMirror website unavailable</h2><p>Check your internet connection and try again.</p><button onclick=\"location.reload()\">Try again</button></main></body></html>
            """
            webView.loadHTMLString(html, baseURL: URL(string: "https://netmirror.app"))
        }
    }
}
