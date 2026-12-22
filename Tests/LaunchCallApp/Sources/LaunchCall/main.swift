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
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private let controller = RootController()
    private var finishing = false

    override init() {
        super.init()
        record("delegate init delegateSet=\(UIApplication.shared.delegate != nil) \(states())")
        logNotifications([("didFinishLaunching", UIApplication.didFinishLaunchingNotification),
                 ("didBecomeActive", UIApplication.didBecomeActiveNotification),
                 ("willResignActive", UIApplication.willResignActiveNotification)])
    }

    private func arguments(_ application: UIApplication) -> String {
        "shared=\(application === UIApplication.shared) delegate=\(application.delegate === self)"
            + " class=\(NSStringFromClass(type(of: application)))"
    }

    func application(_ application: UIApplication,
                     willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        record("will options=\(describe(launchOptions)) \(arguments(application)) \(states())")
        return true
    }

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        record("did options=\(describe(launchOptions)) \(arguments(application)) \(states())")
        let window = UIWindow(frame: UIScreen.main.bounds)
        self.window = window
        record("window made \(describe(window, controller)) windowScene=\(window.windowScene != nil)")
        window.rootViewController = controller
        record("root set \(describe(window, controller))")
        window.makeKeyAndVisible()
        record("made key and visible \(describe(window, controller)) windowScene=\(window.windowScene != nil)")
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        record("applicationDidBecomeActive \(states()) \(describe(window!, controller))")
        guard !finishing else { return }
        finishing = true
        finish { [unowned self] in describe(window!, controller) }
    }
}

record("main")
_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))
