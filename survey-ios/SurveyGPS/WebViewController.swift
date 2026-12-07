import UIKit
import UniformTypeIdentifiers
import WebKit

/// Shows the survey web app, bundled inside the app so it works with no signal, and connects it to
/// native GPS, compass, the share sheet and keeping the screen on.
final class WebViewController: UIViewController, WKScriptMessageHandler, WKUIDelegate, WKNavigationDelegate {
    static let scheme = "surveyapp"

    private var webView: WKWebView!
    private let location = LocationBridge()

    override func loadView() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.setURLSchemeHandler(BundleSchemeHandler(), forURLScheme: Self.scheme)
        config.userContentController.addUserScript(WKUserScript(source: Self.bridgeScript, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        if let saved = try? String(contentsOf: Self.dataFile, encoding: .utf8), saved.hasPrefix("{") {
            // iOS can clear web storage when space runs low: put the safety copy back before the page reads it.
            let restore = "(() => { try { if (localStorage.getItem('survey1.index') !== null) return; const d = \(saved); for (const k of Object.keys(d)) localStorage.setItem(k, d[k]); } catch (e) { console.error(e); } })();"
            config.userContentController.addUserScript(WKUserScript(source: restore, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        config.userContentController.add(WeakMessageHandler(self), name: "survey")

        webView = WKWebView(frame: .zero, configuration: config)
        webView.uiDelegate = self
        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never // the page handles the safe areas itself
        #if DEBUG
        if #available(iOS 16.4, *) { webView.isInspectable = true } // Safari › Develop menu on the Mac
        #endif
        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        location.deliver = { [weak self] fixes in self?.call("window.__nativeFix", [fixes]) }
        location.deliverError = { [weak self] code, message in self?.call("window.__nativeErr", [code, message]) }
        location.deliverHeading = { [weak self] heading, accuracy, isTrue in self?.call("window.__nativeHeading", [heading, accuracy, isTrue]) }
        webView.load(URLRequest(url: URL(string: "\(Self.scheme)://app/index.html")!))
    }

    /// Calls a function in the page with JSON arguments.
    private func call(_ function: String, _ args: [Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: args),
              let json = String(data: data, encoding: .utf8) else { return }
        webView.evaluateJavaScript("\(function) && \(function).apply(null, \(json))", completionHandler: nil)
    }

    // MARK: messages from the page

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], let cmd = body["cmd"] as? String else { return }
        let on = body["on"] as? Bool ?? false
        switch cmd {
        case "start": location.start()
        case "stop": location.stop()
        case "heading":
            if on { location.startHeading() } else { location.stopHeading() }
        case "awake": UIApplication.shared.isIdleTimerDisabled = on
        case "share": share(name: body["name"] as? String ?? "export", base64: body["data"] as? String ?? "")
        case "persist": persist(body["data"] as? String)
        case "openSettings":
            if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
        default: break
        }
    }

    /// Safety copy of all survey data, in the app's Documents folder (visible in the Files app, included in iPhone backups).
    private static var dataFile: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("SurveyGPS-data.json")
    }

    private func persist(_ json: String?) {
        guard let json = json, json.hasPrefix("{"), let data = json.data(using: .utf8) else { return }
        try? data.write(to: Self.dataFile, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    private func share(name: String, base64: String) {
        guard let data = Data(base64Encoded: base64) else { return }
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("exports", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent(name.replacingOccurrences(of: "/", with: "-"))
        do { try data.write(to: file, options: .atomic) } catch { return }
        let sheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
        if let pop = sheet.popoverPresentationController {
            pop.sourceView = view
            pop.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
            pop.permittedArrowDirections = []
        }
        presentOnTop(sheet)
    }

    private func presentOnTop(_ controller: UIViewController) {
        var top: UIViewController = self
        while let next = top.presentedViewController { top = next }
        top.present(controller, animated: true)
    }

    // MARK: alert(), confirm() and prompt() from the page

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        presentOnTop(alert)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        presentOnTop(alert)
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        let alert = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
        alert.addTextField { field in
            field.text = defaultText
            field.clearButtonMode = .whileEditing
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(nil) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak alert] _ in completionHandler(alert?.textFields?.first?.text ?? "") })
        presentOnTop(alert)
    }

    // MARK: navigation: stay on the bundled app, open web links in Safari

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else { return decisionHandler(.cancel) }
        if url.scheme == Self.scheme { return decisionHandler(.allow) }
        if navigationAction.navigationType == .linkActivated, url.scheme == "https" || url.scheme == "http" {
            UIApplication.shared.open(url)
        }
        decisionHandler(.cancel)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        location.stop() // the reloaded page starts GPS again when asked
        webView.reload() // the page saves as it goes, so nothing is lost
    }

    /// Replaces the browser's geolocation with the native GPS and gives the page a few native functions.
    private static let bridgeScript = #"""
    (() => {
      const post = (m) => window.webkit.messageHandlers.survey.postMessage(m);
      const watchers = new Map();
      let next = 1;
      const toPosition = (f) => ({
        coords: { latitude: f.lat, longitude: f.lon, altitude: f.alt ?? null, accuracy: f.acc, altitudeAccuracy: f.vacc ?? null, heading: f.hdg ?? null, speed: f.spd ?? null },
        timestamp: f.t,
      });
      window.__nativeFix = (fixes) => {
        for (const f of fixes) {
          const p = toPosition(f);
          for (const w of [...watchers.values()]) { try { w.ok(p); } catch (e) { console.error(e); } }
        }
      };
      window.__nativeErr = (code, message) => {
        for (const w of [...watchers.values()]) if (w.err) { try { w.err({ code, message }); } catch (e) { console.error(e); } }
      };
      const geo = {
        watchPosition(ok, err) { const id = next++; watchers.set(id, { ok, err }); post({ cmd: "start" }); return id; },
        clearWatch(id) { watchers.delete(id); if (!watchers.size) post({ cmd: "stop" }); },
        getCurrentPosition(ok, err) {
          const id = geo.watchPosition((p) => { geo.clearWatch(id); ok(p); }, (e) => { geo.clearWatch(id); if (err) err(e); });
        },
      };
      Object.defineProperty(navigator, "geolocation", { value: geo, configurable: true });
      window.SurveyNative = {
        share: (name, mime, data) => post({ cmd: "share", name, mime, data }),
        keepAwake: (on) => post({ cmd: "awake", on: !!on }),
        heading: (on) => post({ cmd: "heading", on: !!on }),
        openSettings: () => post({ cmd: "openSettings" }),
        persist: (data) => post({ cmd: "persist", data }),
      };
    })();
    """#
}

/// Serves the bundled web files (the "survey" folder) at surveyapp://app/…, giving the page a fixed
/// origin so the points it saves in local storage persist between launches.
final class BundleSchemeHandler: NSObject, WKURLSchemeHandler {
    private let root = Bundle.main.bundleURL.appendingPathComponent("survey", isDirectory: true).standardizedFileURL

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url else { return }
        let path = url.path.isEmpty || url.path == "/" ? "index.html" : String(url.path.dropFirst())
        let file = root.appendingPathComponent(path).standardizedFileURL
        guard file.path.hasPrefix(root.path + "/"), let data = try? Data(contentsOf: file) else {
            urlSchemeTask.didReceive(HTTPURLResponse(url: url, statusCode: 404, httpVersion: "HTTP/1.1", headerFields: nil)!)
            urlSchemeTask.didFinish()
            return
        }
        let mime = UTType(filenameExtension: file.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
        let headers = ["Content-Type": mime, "Content-Length": String(data.count), "Cache-Control": "no-cache"]
        urlSchemeTask.didReceive(HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: headers)!)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}
}

/// Keeps the web view's message handler from holding the view controller in a retain cycle.
private final class WeakMessageHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?

    init(_ target: WKScriptMessageHandler) {
        self.target = target
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(userContentController, didReceive: message)
    }
}
