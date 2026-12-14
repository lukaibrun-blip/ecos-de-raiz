import UIKit
import WebKit

/// Abre o index.html do jogo dentro de um WKWebView.
///
/// O HTML e servido por um esquema próprio ("ecos://app/...") em vez de file://,
/// para a página ter uma origem de verdade e o localStorage do save funcionar.
final class GameViewController: UIViewController, WKNavigationDelegate, WKURLSchemeHandler {

    private let scheme = "ecos"
    private var webView: WKWebView!
    private var cancelled = Set<ObjectIdentifier>()
    private var triedFileFallback = false

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor(red: 0.043, green: 0.043, blue: 0.063, alpha: 1)

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.setURLSchemeHandler(self, forURLScheme: scheme)

        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.isOpaque = false
        webView.backgroundColor = view.backgroundColor
        webView.scrollView.bounces = false
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.navigationDelegate = self
        view.addSubview(webView)

        load(resource: "index.html")
    }

    private func load(resource: String) {
        if let url = URL(string: "\(scheme)://app/\(resource)") {
            webView.load(URLRequest(url: url))
        }
    }

    // MARK: - WKURLSchemeHandler

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        let id = ObjectIdentifier(urlSchemeTask)
        guard let url = urlSchemeTask.request.url else { return }

        var path = url.path
        if path.isEmpty || path == "/" { path = "/index.html" }
        if path.hasPrefix("/") { path.removeFirst() }

        let file = path as NSString
        let dir = (file.deletingLastPathComponent as NSString)
        let name = file.lastPathComponent as NSString
        let ext = name.pathExtension

        var found: URL?
        if dir.length == 0 {
            found = Bundle.main.url(forResource: name.deletingPathExtension,
                                    withExtension: ext.isEmpty ? nil : ext)
        } else {
            found = Bundle.main.url(forResource: name.deletingPathExtension,
                                    withExtension: ext.isEmpty ? nil : ext,
                                    subdirectory: dir as String)
        }

        guard let fileURL = found, let data = try? Data(contentsOf: fileURL) else {
            if !cancelled.contains(id) {
                urlSchemeTask.didFailWithError(NSError(domain: scheme, code: 404, userInfo: [
                    NSLocalizedDescriptionKey: "Arquivo não encontrado: \(path)"
                ]))
            }
            cancelled.remove(id)
            return
        }

        if cancelled.contains(id) {
            cancelled.remove(id)
            return
        }

        let response = URLResponse(url: url,
                                   mimeType: Self.mimeType(for: ext),
                                   expectedContentLength: data.count,
                                   textEncodingName: "utf-8")
        urlSchemeTask.didReceive(response)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {
        cancelled.insert(ObjectIdentifier(urlSchemeTask))
    }

    private static func mimeType(for ext: String) -> String {
        switch ext.lowercased() {
        case "html", "htm": return "text/html"
        case "js": return "text/javascript"
        case "css": return "text/css"
        case "png": return "image/png"
        case "jpg", "jpeg": return "image/jpeg"
        case "gif": return "image/gif"
        case "svg": return "image/svg+xml"
        case "json": return "application/json"
        case "mp3": return "audio/mpeg"
        case "wav": return "audio/wav"
        default: return "application/octet-stream"
        }
    }

    // MARK: - WKNavigationDelegate

    func webView(_ webView: WKWebView,
                 didFailProvisionalNavigation navigation: WKNavigation!,
                 withError error: Error) {
        // Se o esquema próprio não abrir por algum motivo, tenta o arquivo direto do app.
        guard !triedFileFallback,
              let fileURL = Bundle.main.url(forResource: "index", withExtension: "html") else { return }
        triedFileFallback = true
        webView.loadFileURL(fileURL, allowingReadAccessTo: fileURL.deletingLastPathComponent())
    }
}
