#if canImport(UIKit)
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        LifecycleLogger.shared.log("AppDelegate -> didFinishLaunchingWithOptions")
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        LifecycleLogger.shared.log("AppDelegate -> configurationForConnecting")
        let config = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        LifecycleLogger.shared.log("SceneDelegate -> scene(_:willConnectTo:)")
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UINavigationController(rootViewController: PrimaryLifecycleViewController())
        window.makeKeyAndVisible()
        self.window = window
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        LifecycleLogger.shared.log("SceneDelegate -> sceneDidBecomeActive")
    }

    func sceneWillResignActive(_ scene: UIScene) {
        LifecycleLogger.shared.log("SceneDelegate -> sceneWillResignActive")
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        LifecycleLogger.shared.log("SceneDelegate -> sceneWillEnterForeground")
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        LifecycleLogger.shared.log("SceneDelegate -> sceneDidEnterBackground")
        NotificationCenter.default.post(name: .persistDraftRequested, object: nil)
    }
}

extension Notification.Name {
    static let persistDraftRequested = Notification.Name("Lab4B.persistDraftRequested")
}
#endif
