// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit

// Each record is one line of the launch log (oracle/README.md, "Standalone app launch log").
func record(_ text: String) {
    print("NASHI_LAUNCH: " + text)
    fflush(nil)
}

@MainActor
func states() -> String {
    let application = UIApplication.shared
    let scenes = application.connectedScenes
    let scene = scenes.first.map { String($0.activationState.rawValue) } ?? "none"
    return "app=\(application.applicationState.rawValue) scenes=\(scenes.count) scene=\(scene)"
}

func rect(_ value: CGRect) -> String {
    "\(Double(value.origin.x)),\(Double(value.origin.y)),\(Double(value.size.width)),\(Double(value.size.height))"
}

@MainActor
func describe(_ window: UIWindow, _ controller: UIViewController) -> String {
    let view = controller.viewIfLoaded
    return "hidden=\(window.isHidden) key=\(window.isKeyWindow) frame=\(rect(window.frame))"
        + " loaded=\(controller.isViewLoaded) inWindow=\(view?.window === window)"
        + " superview=\(view?.superview === window) view=\(view.map { rect($0.frame) } ?? "nil")"
}

final class RootController: UIViewController {
    private func note(_ name: String) {
        let window = viewIfLoaded?.window
        record("controller \(name) \(states()) window=\(window != nil) key=\(window?.isKeyWindow == true)"
            + " view=\(viewIfLoaded.map { rect($0.frame) } ?? "nil")")
    }

    override func loadView() {
        note("loadView")
        super.loadView()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        note("viewDidLoad")
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        note("viewWillAppear")
    }
    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        note("viewIsAppearing")
    }
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        note("viewWillLayoutSubviews")
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        note("viewDidLayoutSubviews")
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        note("viewDidAppear")
    }
}

// Observers with a nil queue run inside the posting, so their records stand where the notification was posted.
@MainActor
func logNotifications(_ names: [(String, Notification.Name)]) {
    for (label, name) in names {
        _ = NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { notification in
            let object = notification.object as AnyObject?
            let hasInfo = notification.userInfo != nil
            MainActor.assumeIsolated {
                let sender = object === UIApplication.shared ? "application"
                    : object is UIScene ? "scene" : object == nil ? "nil" : "other"
                record("notification \(label) object=\(sender) userInfo=\(hasInfo) \(states())")
            }
        }
    }
}

// Ends the log after the callbacks that follow the activation have had a second to arrive.
@MainActor
func finish(_ state: @escaping @MainActor () -> String) {
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
        MainActor.assumeIsolated {
            record("end \(states()) \(state())")
            print("NASHI_LAUNCH_ACTIVE")
            fflush(nil)
        }
    }
}

func describe(_ options: [UIApplication.LaunchOptionsKey: Any]?) -> String {
    guard let options else { return "nil" }
    return "[" + options.keys.map(\.rawValue).sorted().joined(separator: ",") + "]"
}
// What the scene's session gives as its scene.
@MainActor
func held(_ scene: UIScene) -> String {
    guard let other = scene.session.scene else { return "nil" }
    return other === scene ? "same" : "other"
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private let controller = RootController()
    private var activated = false

    override init() {
        super.init()
        record("scene delegate init \(states())")
    }


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        record("willConnect held=\(held(scene))")
        record("willConnect session=\(session === scene.session) delegate=\(scene.delegate === self)"
            + " scene=\(session.scene === scene) windowScene=\(scene is UIWindowScene)"
            + " connected=\(UIApplication.shared.connectedScenes.contains(scene))"
            + " delegateClass=\(session.configuration.delegateClass == SceneDelegate.self) \(states())")
        let window = UIWindow(windowScene: scene as! UIWindowScene)
        self.window = window
        record("window made \(describe(window, controller))")
        window.rootViewController = controller
        record("root set \(describe(window, controller))")
        window.makeKeyAndVisible()
        record("made key and visible \(describe(window, controller))")
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        record("sceneWillEnterForeground \(states()) \(describe(window!, controller)) held=\(held(scene))")
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        record("sceneDidBecomeActive \(states()) \(describe(window!, controller)) held=\(held(scene))")
        guard !activated else { return }
        activated = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            MainActor.assumeIsolated {
                record("opening Settings \(states())")
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
            }
        }
    }

    func sceneWillResignActive(_ scene: UIScene) {
        record("sceneWillResignActive \(states()) own=\(scene.activationState.rawValue)")
        finish { [unowned self] in describe(window!, controller) }
    }
}

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    override init() {
        super.init()
        record("delegate init delegateSet=\(UIApplication.shared.delegate != nil) \(states())")
        logNotifications([("didFinishLaunching", UIApplication.didFinishLaunchingNotification),
                 ("sceneWillConnect", UIScene.willConnectNotification),
                 ("sceneWillEnterForeground", UIScene.willEnterForegroundNotification),
                 ("sceneDidActivate", UIScene.didActivateNotification),
                 ("didBecomeActive", UIApplication.didBecomeActiveNotification),
                 ("sceneWillDeactivate", UIScene.willDeactivateNotification),
                 ("willResignActive", UIApplication.willResignActiveNotification)])
        _ = NotificationCenter.default.addObserver(forName: UIScene.willConnectNotification, object: nil, queue: nil) { notification in
            let scene = notification.object as! UIScene
            MainActor.assumeIsolated { record("notification sceneWillConnect held=\(held(scene))") }
        }
    }

    func application(_ application: UIApplication,
                     willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        record("will options=\(describe(launchOptions)) \(states())")
        return true
    }

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        record("did options=\(describe(launchOptions)) \(states())")
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let held = connectingSceneSession.configuration
        record("configurationForConnecting role=\(connectingSceneSession.role.rawValue) name=\(held.name ?? "nil")"
            + " sceneClass=\(held.sceneClass != nil) delegateClass=\(held.delegateClass != nil)"
            + " scene=\(connectingSceneSession.scene != nil) \(states())")
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        record("applicationDidBecomeActive \(states())")
    }
}
