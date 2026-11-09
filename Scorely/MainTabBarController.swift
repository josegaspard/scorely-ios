import UIKit
import WebKit
import SafariServices

/// Pestañas nativas: Hoy · Resultados · Noticias (web de la edición elegida) · Ajustes (nativo).
final class MainTabBarController: UITabBarController, UITabBarControllerDelegate {
    private(set) var edition: Edition
    private var today: WebViewController!
    private var results: WebViewController!
    private var news: WebViewController!
    private let haptic = UISelectionFeedbackGenerator()

    init(edition: Edition) {
        self.edition = edition
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) no se usa") }

    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = Brand.background
        appearance.shadowColor = UIColor(white: 1, alpha: 0.08)
        for item in [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance] {
            item.normal.iconColor = UIColor(white: 1, alpha: 0.55)
            item.normal.titleTextAttributes = [.foregroundColor: UIColor(white: 1, alpha: 0.55)]
            item.selected.iconColor = Brand.accent
            item.selected.titleTextAttributes = [.foregroundColor: Brand.accent]
        }
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) { tabBar.scrollEdgeAppearance = appearance }

        build()

        // Capturas para la ficha de la tienda: -startTab 0…3
        let start = UserDefaults.standard.integer(forKey: "startTab")
        if (0...3).contains(start) { selectedIndex = start }
    }

    private func build() {
        let t = edition.t
        today = WebViewController(startURL: edition.home, strings: t)
        results = WebViewController(startURL: edition.results, strings: t)
        news = WebViewController(startURL: edition.news, strings: t)
        let settings = UINavigationController(rootViewController: SettingsViewController(tabs: self))
        settings.navigationBar.prefersLargeTitles = true

        today.tabBarItem = UITabBarItem(title: t.today, image: UIImage(systemName: "sportscourt"), selectedImage: UIImage(systemName: "sportscourt.fill"))
        results.tabBarItem = UITabBarItem(title: t.results, image: UIImage(systemName: "list.number"), tag: 1)
        news.tabBarItem = UITabBarItem(title: t.news, image: UIImage(systemName: "newspaper"), selectedImage: UIImage(systemName: "newspaper.fill"))
        settings.tabBarItem = UITabBarItem(title: t.settings, image: UIImage(systemName: "gearshape"), selectedImage: UIImage(systemName: "gearshape.fill"))
        viewControllers = [today, results, news, settings]
    }

    func change(to e: Edition) {
        guard e != edition else { return }
        Edition.save(e)
        edition = e
        let current = selectedIndex
        build()
        selectedIndex = current
    }

    /// Abre una URL de scorely.tv en la pestaña Hoy (enlaces profundos, «Mi cuenta»).
    func openInToday(_ url: URL) {
        selectedIndex = 0
        today.load(url)
    }

    func open(deepLink url: URL) {
        if let nav = viewControllers?.last as? UINavigationController { nav.popToRootViewController(animated: false) }
        selectedIndex = 0
        today.open(deepLink: url)
    }

    /// Pantalla nativa del widget «Tus partidos de hoy» (desde Ajustes; también para las capturas)
    func showWidgetPreview() {
        selectedIndex = 3
        guard let nav = viewControllers?.last as? UINavigationController else { return }
        nav.pushViewController(WidgetPreviewController(edition: edition) { [weak self] in self?.open(deepLink: $0) }, animated: false)
    }

    func tabBarController(_ tbc: UITabBarController, shouldSelect vc: UIViewController) -> Bool {
        haptic.selectionChanged()
        if vc === selectedViewController, let web = vc as? WebViewController { web.tabReselected() }
        return true
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    override var childForStatusBarStyle: UIViewController? { nil }
}

/// Primera vez: elegir edición (país). Nativo, con la sugerida por la región del teléfono arriba.
final class EditionPickerViewController: UITableViewController {
    private let current: Edition?
    private let onPick: (Edition) -> Void
    private let editions: [Edition]

    init(current: Edition?, onPick: @escaping (Edition) -> Void) {
        self.current = current
        self.onPick = onPick
        let s = Edition.suggested
        editions = [s] + Edition.all.filter { $0 != s }
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) no se usa") }

    private var t: Strings { (current ?? Edition.suggested).t }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = t.chooseEdition
        overrideUserInterfaceStyle = .dark
        tableView.backgroundColor = Brand.background
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "c")
    }

    override func tableView(_ tv: UITableView, titleForFooterInSection section: Int) -> String? { t.chooseEditionBody }
    override func tableView(_ tv: UITableView, numberOfRowsInSection section: Int) -> Int { editions.count }

    override func tableView(_ tv: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let c = tv.dequeueReusableCell(withIdentifier: "c", for: ip)
        let e = editions[ip.row]
        var conf = c.defaultContentConfiguration()
        conf.text = "\(e.flag)  \(e.name)"
        c.contentConfiguration = conf
        c.accessoryType = e == current ? .checkmark : .none
        c.tintColor = Brand.accent
        return c
    }

    override func tableView(_ tv: UITableView, didSelectRowAt ip: IndexPath) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onPick(editions[ip.row])
    }
}

/// Ajustes nativos: edición, cuenta, caché, privacidad, versión.
final class SettingsViewController: UITableViewController {
    private weak var tabs: MainTabBarController?
    private var t: Strings { tabs?.edition.t ?? Edition.suggested.t }

    private enum Row { case edition, account, notifications, widget, clearCache, privacy, contact, version }
    private let sections: [[Row]] = [[.edition, .account], [.notifications, .widget], [.clearCache, .privacy, .contact], [.version]]

    init(tabs: MainTabBarController) {
        self.tabs = tabs
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) no se usa") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = t.settings
        overrideUserInterfaceStyle = .dark
        tableView.backgroundColor = Brand.background
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "c")
        NotificationCenter.default.addObserver(self, selector: #selector(pushChanged), name: NativePush.stateChanged, object: nil)
    }

    @objc private func pushChanged() { if isViewLoaded { tableView.reloadData() } }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    override func numberOfSections(in tv: UITableView) -> Int { sections.count }
    override func tableView(_ tv: UITableView, numberOfRowsInSection s: Int) -> Int { sections[s].count }
    override func tableView(_ tv: UITableView, titleForFooterInSection s: Int) -> String? { s == 3 ? t.aboutBody : nil }

    override func tableView(_ tv: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let c = UITableViewCell(style: .value1, reuseIdentifier: "c")
        var conf = UIListContentConfiguration.valueCell()
        let e = tabs?.edition
        c.accessoryType = .disclosureIndicator
        c.selectionStyle = .default
        switch sections[ip.section][ip.row] {
        case .edition:
            conf.text = t.edition; conf.secondaryText = e.map { "\($0.flag) \($0.name)" }
            conf.image = UIImage(systemName: "globe")
        case .account:
            conf.text = t.account; conf.image = UIImage(systemName: "person.crop.circle")
        case .notifications:
            let p = NativePush.shared.permission
            conf.text = t.notifications; conf.image = UIImage(systemName: "bell.badge")
            conf.secondaryText = p == "granted" ? t.notifOn : p == "denied" ? t.notifOff : t.notifAsk
        case .widget:
            conf.text = t.widget; conf.image = UIImage(systemName: "square.grid.2x2")
        case .clearCache:
            conf.text = t.clearCache; conf.image = UIImage(systemName: "arrow.clockwise.circle")
            c.accessoryType = .none
        case .privacy:
            conf.text = t.privacy; conf.image = UIImage(systemName: "hand.raised")
        case .contact:
            conf.text = t.contact; conf.image = UIImage(systemName: "envelope")
        case .version:
            let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
            let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
            conf.text = t.version; conf.secondaryText = "\(v) (\(b))"
            conf.image = UIImage(systemName: "info.circle")
            c.accessoryType = .none; c.selectionStyle = .none
        }
        conf.imageProperties.tintColor = Brand.accent
        c.contentConfiguration = conf
        return c
    }

    override func tableView(_ tv: UITableView, didSelectRowAt ip: IndexPath) {
        tv.deselectRow(at: ip, animated: true)
        guard let tabs else { return }
        switch sections[ip.section][ip.row] {
        case .edition:
            let picker = EditionPickerViewController(current: tabs.edition) { [weak self, weak tabs] e in
                tabs?.change(to: e)
                self?.navigationController?.popViewController(animated: true)
            }
            navigationController?.pushViewController(picker, animated: true)
        case .account:
            tabs.openInToday(tabs.edition.account)
        case .notifications:
            if NativePush.shared.permission == "default" {
                NativePush.shared.subscribe { [weak self] _ in self?.tableView.reloadData() }
            } else if let u = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(u)   // activar o quitar en Ajustes del iPhone
            }
        case .widget:
            navigationController?.pushViewController(WidgetPreviewController(edition: tabs.edition) { [weak tabs] in tabs?.open(deepLink: $0) }, animated: true)
        case .clearCache:
            let types: Set<String> = [WKWebsiteDataTypeDiskCache, WKWebsiteDataTypeMemoryCache, WKWebsiteDataTypeFetchCache]
            WKWebsiteDataStore.default().removeData(ofTypes: types, modifiedSince: .distantPast) { [weak self] in
                guard let self else { return }
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                let a = UIAlertController(title: self.t.cacheCleared, message: nil, preferredStyle: .alert)
                self.present(a, animated: true)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { a.dismiss(animated: true) }
            }
        case .privacy:
            let s = SFSafariViewController(url: tabs.edition.privacy)
            s.preferredControlTintColor = Brand.accent
            present(s, animated: true)
        case .contact:
            tabs.openInToday(tabs.edition.contact)
        case .version:
            break
        }
    }
}
