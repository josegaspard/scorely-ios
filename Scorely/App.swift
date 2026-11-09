import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    /// Enlace que llegó antes de tener las pestañas (aviso tocado con la app cerrada, Universal Link en el primer arranque)
    private var pending: URL?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.backgroundColor = Brand.background
        window.overrideUserInterfaceStyle = .dark
        window.tintColor = Brand.accent
        self.window = window

        NativePush.shared.open = { [weak self] url in self?.route(url) }
        NativePush.shared.start()

        if let e = Edition.saved {
            Edition.save(e)
            window.rootViewController = MainTabBarController(edition: e)
        } else {
            // Primera vez: elegir edición
            let picker = EditionPickerViewController(current: nil) { [weak self] e in
                Edition.save(e)
                guard let self, let window = self.window else { return }
                UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve) {
                    window.rootViewController = MainTabBarController(edition: e)
                }
                if let u = self.pending { self.pending = nil; self.route(u) }
            }
            let nav = UINavigationController(rootViewController: picker)
            nav.navigationBar.prefersLargeTitles = true
            window.rootViewController = nav
        }
        window.makeKeyAndVisible()

        // Capturas de la ficha: -widgetPreview 1 abre la pantalla del widget, -askPush 1 pide el permiso de avisos
        let args = UserDefaults.standard
        if args.bool(forKey: "widgetPreview"), let tabs = window.rootViewController as? MainTabBarController {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { tabs.showWidgetPreview() }
        }
        if args.bool(forKey: "askPush") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { NativePush.shared.request { _ in } }
        }
        return true
    }

    // Esquema scorely:// (widget, enlaces propios) → abrir esa página dentro de la app
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        route(url)
        return true
    }

    // Universal Links: https://scorely.tv/... abre la app (Associated Domains applinks:scorely.tv + apple-app-site-association)
    func application(_ application: UIApplication, continue userActivity: NSUserActivity,
                     restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb, let url = userActivity.webpageURL,
              WebViewController.isInternal(url) else { return false }
        route(url)
        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        NativePush.shared.didRegister(deviceToken)
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        NativePush.shared.didFail(error)
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        NativePush.shared.refresh()   // el usuario pudo cambiar el permiso en Ajustes del iPhone
    }

    private func route(_ url: URL) {
        if let tabs = window?.rootViewController as? MainTabBarController { tabs.open(deepLink: url) } else { pending = url }
    }
}

enum Brand {
    static let background = UIColor(red: 11 / 255, green: 19 / 255, blue: 36 / 255, alpha: 1)
    static let accent = UIColor(red: 68 / 255, green: 185 / 255, blue: 53 / 255, alpha: 1)
}
