import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.backgroundColor = Brand.background
        window.overrideUserInterfaceStyle = .dark
        window.tintColor = Brand.accent
        if let e = Edition.saved {
            window.rootViewController = MainTabBarController(edition: e)
        } else {
            // Primera vez: elegir edición
            let picker = EditionPickerViewController(current: nil) { [weak self] e in
                Edition.save(e)
                guard let window = self?.window else { return }
                UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve) {
                    window.rootViewController = MainTabBarController(edition: e)
                }
            }
            let nav = UINavigationController(rootViewController: picker)
            nav.navigationBar.prefersLargeTitles = true
            window.rootViewController = nav
        }
        window.makeKeyAndVisible()
        self.window = window
        return true
    }

    // Esquema scorely:// → abrir esa página dentro de la app
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        (window?.rootViewController as? MainTabBarController)?.open(deepLink: url)
        return true
    }
}

enum Brand {
    static let background = UIColor(red: 11 / 255, green: 19 / 255, blue: 36 / 255, alpha: 1)
    static let accent = UIColor(red: 25 / 255, green: 195 / 255, blue: 125 / 255, alpha: 1)
}
