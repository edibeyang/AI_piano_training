import SwiftUI
import WebKit

/// 通过 OSMD 渲染 MusicXML 的 WebView 包装。
struct ScoreWebView: UIViewRepresentable {
    let musicXMLData: Data
    var darkMode: Bool = false

    func makeUIView(context: Context) -> WKWebView {
        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true

        let config = WKWebViewConfiguration()
        config.defaultWebpagePreferences = preferences

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = true
        webView.scrollView.showsVerticalScrollIndicator = true
        webView.backgroundColor = .clear
        webView.isOpaque = false
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard let xml = String(data: musicXMLData, encoding: .utf8),
              let baseURL = ScoreRenderer.webBaseURL else { return }

        let html = ScoreRenderer.html(musicXML: xml, darkMode: darkMode)
        webView.loadHTMLString(html, baseURL: baseURL)
    }
}
