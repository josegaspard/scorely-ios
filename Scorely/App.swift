import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = WebViewController()
        window.backgroundColor = Brand.background
        window.makeKeyAndVisible()
        self.window = window
        return true
    }

    // Enlaces universales / esquema scorely:// → abrir esa página dentro de la app
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        (window?.rootViewController as? WebViewController)?.open(deepLink: url)
        return true
    }
}

enum Brand {
    static let home = URL(string: "https://scorely.bet/")!
    static let background = UIColor(red: 11 / 255, green: 19 / 255, blue: 36 / 255, alpha: 1)
    static let accent = UIColor(red: 25 / 255, green: 195 / 255, blue: 125 / 255, alpha: 1)
}
