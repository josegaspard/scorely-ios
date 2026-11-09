import UIKit
import WebKit
import SafariServices
import WidgetKit

/// Scorely dentro de la app: carga https://scorely.tv a pantalla completa.
/// - Marca la sesión como «en app» (sessionStorage sc_app=1) antes de que cargue la página: la web oculta entonces
///   banners de casas de apuestas, enlaces /ir/<operador>/ y patrocinados (misma regla que la app Android, lib/views.js).
/// - Los enlaces de scorely.tv se quedan en la app; los externos abren en Safari; /ir/ se bloquea.
final class WebViewController: UIViewController {
    private(set) var webView: WKWebView!
    private(set) var startURL: URL
    private let strings: Strings
    /// Un solo almacén de cookies/sesión para todas las pestañas (el login vale en todas)
    static let processPool = WKProcessPool()

    init(startURL: URL, strings: Strings) {
        self.startURL = startURL
        self.strings = strings
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) no se usa") }
    private let progress = UIProgressView(progressViewStyle: .bar)
    private let refresh = UIRefreshControl()
    private lazy var offline = OfflineView(strings: strings)
    private var progressObs: NSKeyValueObservation?
    private var baseScripts: ArraySlice<WKUserScript> = []

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Brand.background

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .default()
        config.processPool = Self.processPool
        config.applicationNameForUserAgent = "ScorelyApp-iOS/1.0 Mobile/15E148 Safari/604.1"
        let mark = """
        (function(){try{if(/(^|\\.)scorely\\.tv$/.test(location.hostname)){sessionStorage.setItem('sc_app','1');localStorage.setItem('sc_app','1');document.documentElement.classList.add('en-app');}}catch(e){}})();
        """
        config.userContentController.addUserScript(
            WKUserScript(source: mark, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        // Sin seguimiento publicitario dentro de la app (App Store «Tracking: No»): modo de consentimiento de Google
        // con almacenamiento y señales de anuncios denegados antes de que cargue GTM; la analítica normal sigue.
        let consent = """
        window.dataLayer=window.dataLayer||[];function gtag(){dataLayer.push(arguments);}
        gtag('consent','default',{ad_storage:'denied',ad_user_data:'denied',ad_personalization:'denied',analytics_storage:'granted'});
        gtag('set','allow_google_signals',false);gtag('set','allow_ad_personalization_signals',false);
        """
        config.userContentController.addUserScript(
            WKUserScript(source: consent, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        // Sin marcas de casas de apuestas en las cuotas (norma 5.3): «1X2 · DraftKings» → «1X2», etc.
        let noBrands = """
        (function(){var L=(document.documentElement.lang||'es').slice(0,2),M=L==='en'?'the market':L==='pt'?'o mercado':'el mercado';
        var R=[[/\\s*·\\s*DraftKings/g,''],[/^\\s*DraftKings\\s*$/,''],[/(Cuotas|Odds) de DraftKings/g,'$1'],[/DraftKings odds/g,'Odds'],
        [/(pela|pelo|por) (a )?DraftKings/g,L==='pt'?'pelo mercado':'por '+M],[/(da|de) DraftKings/g,L==='pt'?'do mercado':'del mercado'],
        [/by DraftKings/g,'by the market'],[/ a DraftKings/g,' '+M],[/DraftKings/g,M]];
        function fix(n){var v=n.nodeValue;if(v.indexOf('DraftKings')<0)return;R.forEach(function(r){v=v.replace(r[0],r[1]);});n.nodeValue=v;}
        function clean(root){var w=document.createTreeWalker(root,NodeFilter.SHOW_TEXT),n;while((n=w.nextNode()))fix(n);}
        clean(document.body);new MutationObserver(function(ms){ms.forEach(function(m){m.addedNodes.forEach(function(x){
        if(x.nodeType===1)clean(x);else if(x.nodeType===3)fix(x);});});}).observe(document.body,{childList:true,subtree:true});})();
        """
        config.userContentController.addUserScript(
            WKUserScript(source: noBrands, injectionTime: .atDocumentEnd, forMainFrameOnly: true))

        // Botón «Compartir» de la web (navigator.share) → hoja de compartir nativa del iPhone
        let share = """
        (function(){var h=window.webkit&&window.webkit.messageHandlers&&window.webkit.messageHandlers.share;if(!h)return;
        navigator.share=function(d){d=d||{};h.postMessage({title:String(d.title||document.title),url:String(d.url||location.href),text:String(d.text||'')});return Promise.resolve();};
        navigator.canShare=function(){return true;};})();
        """
        config.userContentController.addUserScript(
            WKUserScript(source: share, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.add(WeakMessageHandler(self), name: "share")
        // Avisos nativos: Notification/PushManager de la app para la web (ver Push.swift)
        config.userContentController.addUserScript(
            WKUserScript(source: NativePush.shared.script(), injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.add(WeakMessageHandler(self), name: "scorelyPush")
        baseScripts = config.userContentController.userScripts.dropLast()
        NotificationCenter.default.addObserver(self, selector: #selector(pushStateChanged), name: NativePush.stateChanged, object: nil)

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = Brand.background
        webView.scrollView.backgroundColor = Brand.background
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        if #available(iOS 16.4, *) { webView.isInspectable = true }
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)

        refresh.tintColor = Brand.accent
        refresh.addTarget(self, action: #selector(reload), for: .valueChanged)
        webView.scrollView.refreshControl = refresh

        progress.progressTintColor = Brand.accent
        progress.trackTintColor = .clear
        progress.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(progress)

        offline.isHidden = true
        offline.retry.addTarget(self, action: #selector(retry), for: .touchUpInside)
        offline.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(offline)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            progress.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            progress.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            progress.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            progress.heightAnchor.constraint(equalToConstant: 2),
            offline.topAnchor.constraint(equalTo: view.topAnchor),
            offline.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            offline.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            offline.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])

        progressObs = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] wv, _ in
            guard let self else { return }
            self.progress.setProgress(Float(wv.estimatedProgress), animated: true)
            self.progress.isHidden = wv.estimatedProgress >= 1
        }

        webView.load(URLRequest(url: startURL))
    }

    /// Cambio de edición: nueva página de inicio de la pestaña.
    func reset(to url: URL) {
        startURL = url
        if isViewLoaded { webView.load(URLRequest(url: url)) }
    }

    /// Tocar otra vez la pestaña: arriba del todo; si ya está arriba, a la página inicial de la pestaña.
    func tabReselected() {
        let sv = webView.scrollView
        let top = -sv.adjustedContentInset.top
        if sv.contentOffset.y > top + 1 {
            sv.setContentOffset(CGPoint(x: 0, y: top), animated: true)
        } else if webView.url?.absoluteString != startURL.absoluteString {
            webView.load(URLRequest(url: startURL))
        }
    }

    func load(_ url: URL) {
        if isViewLoaded { webView.load(URLRequest(url: url)) } else { startURL = url }
    }

    func open(deepLink url: URL) {
        var target = url
        if url.scheme == "scorely" {
            var c = URLComponents()
            c.scheme = "https"; c.host = "scorely.tv"
            c.path = "/" + [url.host, url.path].compactMap { $0 }.joined().trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            c.query = url.query
            target = c.url ?? startURL
        }
        guard Self.isInternal(target) else { return }
        webView.load(URLRequest(url: target))
    }

    @objc private func reload() { webView.reload() }

    @objc private func retry() {
        offline.isHidden = true
        if webView.url == nil { webView.load(URLRequest(url: startURL)) } else { webView.reload() }
    }

    static func isInternal(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        return host == "scorely.tv" || host.hasSuffix(".scorely.tv")
    }

    private static func isAffiliate(_ url: URL) -> Bool {
        isInternal(url) && url.path.hasPrefix("/ir/")
    }

    fileprivate func openOutside(_ url: URL) {
        if url.scheme == "http" || url.scheme == "https" {
            let safari = SFSafariViewController(url: url)
            safari.preferredControlTintColor = Brand.accent
            safari.preferredBarTintColor = Brand.background
            present(safari, animated: true)
        } else {
            UIApplication.shared.open(url)
        }
    }
}

extension WebViewController: WKScriptMessageHandler {
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "scorelyPush" { return handlePush(message.body) }
        guard message.name == "share", let body = message.body as? [String: String] else { return }
        var items: [Any] = []
        if let u = body["url"].flatMap(URL.init(string:)) { items.append(u) }
        let title = body["title"] ?? ""
        if !title.isEmpty { items.insert(title, at: 0) }
        guard !items.isEmpty else { return }
        let sheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
        sheet.popoverPresentationController?.sourceView = view
        present(sheet, animated: true)
    }
}

extension WebViewController {
    /// La web pidió permiso o suscripción: se contesta a window.__scorelyPush(id, ok, {perm, token})
    fileprivate func handlePush(_ body: Any) {
        guard let b = body as? [String: Any], let id = b["id"] as? Int, let cmd = b["cmd"] as? String else { return }
        let reply: (Bool, [String: String]) -> Void = { [weak self] ok, v in
            guard let json = try? JSONSerialization.data(withJSONObject: v), let js = String(data: json, encoding: .utf8) else { return }
            self?.webView.evaluateJavaScript("window.__scorelyPush&&window.__scorelyPush(\(id),\(ok),\(js))")
        }
        let push = NativePush.shared
        if cmd == "permission" {
            push.request { reply(true, ["perm": $0]) }
        } else if cmd == "subscribe" {
            push.subscribe { t in
                if let t { reply(true, ["perm": push.permission, "token": t]) }
                else { reply(false, ["perm": push.permission, "error": push.permission == "denied" ? "denied" : "unsupported"]) }
            }
        }
    }

    @objc fileprivate func pushStateChanged() {
        guard isViewLoaded, let ucc = webView?.configuration.userContentController else { return }
        // la próxima página ya nace con el estado nuevo; la actual se actualiza al momento
        ucc.removeAllUserScripts()
        baseScripts.forEach { ucc.addUserScript($0) }
        ucc.addUserScript(WKUserScript(source: NativePush.shared.script(), injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let p = NativePush.shared
        webView.evaluateJavaScript("window.__scorelyPushState&&window.__scorelyPushState('\(p.permission)',\(p.token.map { "'\($0)'" } ?? "null"))")
    }

    /// Copia los equipos con aviso (localStorage sc_teams de la web) al App Group para el widget.
    fileprivate func syncTeamsForWidget() {
        webView.evaluateJavaScript("localStorage.getItem('sc_teams')") { v, _ in
            guard let s = v as? String, let d = s.data(using: .utf8),
                  let arr = (try? JSONSerialization.jsonObject(with: d)) as? [[String: Any]] else { return }
            let teams = arr.compactMap { t -> String? in
                let i = (t["id"] as? String) ?? (t["id"] as? Int).map(String.init(describing:))
                guard let l = t["lid"] as? String, let i else { return nil }
                return "\(l):\(i)"
            }.joined(separator: ",")
            if AppGroup.defaults.string(forKey: "teams") != teams {
                AppGroup.defaults.set(teams, forKey: "teams")
                WidgetCenter.shared.reloadAllTimelines()
            }
        }
    }
}

/// Evita el ciclo de retención WKUserContentController → controlador.
final class WeakMessageHandler: NSObject, WKScriptMessageHandler {
    private weak var target: WKScriptMessageHandler?
    init(_ target: WKScriptMessageHandler) { self.target = target }
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(ucc, didReceive: message)
    }
}

extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url else { return decisionHandler(.cancel) }
        if Self.isAffiliate(url) { return decisionHandler(.cancel) }
        // iframes (vídeos de YouTube, etc.) se cargan tal cual
        if action.targetFrame?.isMainFrame == false { return decisionHandler(.allow) }
        if Self.isInternal(url) || url.scheme == "about" || url.scheme == "blob" || url.scheme == "data" {
            return decisionHandler(.allow)
        }
        decisionHandler(.cancel)
        openOutside(url)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        refresh.endRefreshing()
        offline.isHidden = true
        syncTeamsForWidget()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handle(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handle(error)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.reload()
    }

    private func handle(_ error: Error) {
        refresh.endRefreshing()
        let e = error as NSError
        if e.domain == NSURLErrorDomain && e.code == NSURLErrorCancelled { return }
        if e.domain == "WebKitErrorDomain" && e.code == 102 { return } // navegación interrumpida por política
        offline.isHidden = false
    }
}

extension WebViewController: WKUIDelegate {
    // target="_blank" y window.open
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url {
            if Self.isAffiliate(url) { return nil }
            if Self.isInternal(url) { webView.load(action.request) } else { openOutside(url) }
        }
        return nil
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        present(a, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: strings.cancel, style: .cancel) { _ in completionHandler(false) })
        a.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        present(a, animated: true)
    }
}

/// Pantalla sin conexión con botón de reintentar.
final class OfflineView: UIView {
    let retry = UIButton(type: .system)

    init(strings: Strings) {
        super.init(frame: .zero)
        backgroundColor = Brand.background

        let icon = UIImageView(image: UIImage(systemName: "wifi.slash"))
        icon.tintColor = Brand.accent
        icon.contentMode = .scaleAspectFit
        icon.heightAnchor.constraint(equalToConstant: 56).isActive = true

        let title = UILabel()
        title.text = strings.offlineTitle
        title.font = .systemFont(ofSize: 22, weight: .bold)
        title.textColor = .white

        let body = UILabel()
        body.text = strings.offlineBody
        body.font = .systemFont(ofSize: 16)
        body.textColor = UIColor(white: 1, alpha: 0.7)
        body.numberOfLines = 0
        body.textAlignment = .center

        retry.setTitle(strings.retry, for: .normal)
        retry.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        retry.setTitleColor(Brand.background, for: .normal)
        retry.backgroundColor = Brand.accent
        retry.layer.cornerRadius = 10
        retry.contentEdgeInsets = UIEdgeInsets(top: 12, left: 28, bottom: 12, right: 28)

        let stack = UIStackView(arrangedSubviews: [icon, title, body, retry])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 14
        stack.setCustomSpacing(24, after: body)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) no se usa") }
}
