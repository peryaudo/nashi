// SPDX-License-Identifier: Apache-2.0
// Turns the interface by every public way of an app and records sizes, safe areas and calls.
import Foundation
import SwiftUI
import UIKit

// Each record is one line of the launch log (oracle/README.md, "Standalone app launch log").
func record(_ text: String) {
    print("NASHI_LAUNCH: " + text)
    fflush(nil)
}

func size(_ value: CGSize) -> String { "\(Double(value.width)),\(Double(value.height))" }
func rect(_ value: CGRect) -> String { "\(Double(value.origin.x)),\(Double(value.origin.y)),\(size(value.size))" }
func insets(_ value: UIEdgeInsets) -> String {
    "\(Double(value.top)),\(Double(value.left)),\(Double(value.bottom)),\(Double(value.right))"
}
func insets(_ value: EdgeInsets) -> String {
    "\(Double(value.top)),\(Double(value.leading)),\(Double(value.bottom)),\(Double(value.trailing))"
}

// What the app answers when the system asks, and whether it asked since the last snapshot.
var delegateMask = UIInterfaceOrientationMask.allButUpsideDown
var controllerMask = UIInterfaceOrientationMask.allButUpsideDown
var delegateAsked = false
var controllerAsked = false

final class RootController: UIViewController {
    var statusHidden = false

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        controllerAsked = true
        return controllerMask
    }
    override var prefersStatusBarHidden: Bool { statusHidden }

    override func viewWillTransition(to size: CGSize, with coordinator: any UIViewControllerTransitionCoordinator) {
        record("viewWillTransition to=\(Orientation.size(size)) view=\(rect(view.frame))")
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: nil) { _ in
            MainActor.assumeIsolated { record("transition completed view=\(rect(self.view.frame))") }
        }
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        record("viewSafeAreaInsetsDidChange \(insets(view.safeAreaInsets))")
    }
}

var swiftUIGeometry = "none"

func note(_ proxy: GeometryProxy) {
    swiftUIGeometry = "size=\(size(proxy.size)) safe=\(insets(proxy.safeAreaInsets))"
}

struct Content: View {
    var hidden: Bool

    var body: some View {
        GeometryReader { proxy in
            let _ = note(proxy)
            Color.clear
        }
        .statusBarHidden(hidden)
        .persistentSystemOverlays(hidden ? .hidden : .automatic)
    }
}

@MainActor
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private let controller = RootController()
    private var host: UIHostingController<Content>?
    private var started = false

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        let window = UIWindow(windowScene: scene as! UIWindowScene)
        self.window = window
        window.rootViewController = controller
        window.makeKeyAndVisible()
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        guard !started else { return }
        started = true
        run(steps(), from: 0)
    }

    private var windowScene: UIWindowScene { window!.windowScene! }

    private func snapshot(_ name: String) {
        let window = window!
        let root = window.rootViewController!
        let traits = root.traitCollection
        record("\(name) screen=\(rect(window.screen.bounds)) window=\(rect(window.frame))"
            + " windowSafe=\(insets(window.safeAreaInsets)) view=\(rect(root.view.frame))"
            + " viewSafe=\(insets(root.view.safeAreaInsets))")
        record("\(name) orientation=\(windowScene.effectiveGeometry.interfaceOrientation.rawValue)"
            + " horizontal=\(traits.horizontalSizeClass.rawValue) vertical=\(traits.verticalSizeClass.rawValue)"
            + " statusBarHidden=\(windowScene.statusBarManager?.isStatusBarHidden.description ?? "nil")"
            + " askedDelegate=\(delegateAsked) askedController=\(controllerAsked)")
        if host != nil { record("\(name) swiftui \(swiftUIGeometry)") }
        delegateAsked = false
        controllerAsked = false
    }

    private func request(_ mask: UIInterfaceOrientationMask) {
        record("request \(mask.rawValue)")
        windowScene.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: mask)) { error in
            let error = error as NSError
            record("request error domain=\(error.domain) code=\(error.code) description=\(error.localizedDescription)")
        }
        record("request returned orientation=\(windowScene.effectiveGeometry.interfaceOrientation.rawValue)"
            + " screen=\(rect(window!.screen.bounds))")
    }

    private func update(_ mask: UIInterfaceOrientationMask) {
        record("controller supports \(mask.rawValue)")
        controllerMask = mask
        window!.rootViewController!.setNeedsUpdateOfSupportedInterfaceOrientations()
        record("update returned orientation=\(windowScene.effectiveGeometry.interfaceOrientation.rawValue)")
    }

    private func hideStatusBar(_ hidden: Bool) {
        controller.statusHidden = hidden
        controller.setNeedsStatusBarAppearanceUpdate()
    }

    private func steps() -> [(String, @MainActor () -> Void)] {
        [
            ("launch", {}),
            ("landscape", { self.request(.landscapeRight) }),
            ("portrait", { self.request(.portrait) }),
            ("only-landscape", { self.update(.landscape) }),
            ("only-portrait", { self.update(.portrait) }),
            ("refused-by-controller", { self.request(.landscapeRight) }),
            ("refused-by-delegate", {
                delegateMask = .portrait
                self.update(.allButUpsideDown)
                self.request(.landscapeRight)
            }),
            ("either-landscape", {
                delegateMask = .allButUpsideDown
                self.request(.landscape)
            }),
            ("landscape-status-hidden", { self.hideStatusBar(true) }),
            ("portrait-status-hidden", { self.request(.portrait) }),
            ("portrait-status-shown", { self.hideStatusBar(false) }),
            ("swiftui", {
                let host = UIHostingController(rootView: Content(hidden: false))
                self.host = host
                record("host supports \(host.supportedInterfaceOrientations.rawValue)")
                self.window!.rootViewController = host
            }),
            ("swiftui-landscape", { self.request(.landscapeRight) }),
            ("swiftui-portrait", { self.request(.portrait) }),
            ("swiftui-hidden", { self.host!.rootView = Content(hidden: true) }),
        ]
    }

    // One step a second, so that a rotation is over before its snapshot.
    private func run(_ steps: [(String, @MainActor () -> Void)], from index: Int) {
        guard index < steps.count else {
            print("NASHI_LAUNCH_ACTIVE")
            fflush(nil)
            return
        }
        steps[index].1()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            MainActor.assumeIsolated {
                self.snapshot(steps[index].0)
                self.run(steps, from: index + 1)
            }
        }
    }
}

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        record("masks portrait=\(UIInterfaceOrientationMask.portrait.rawValue)"
            + " landscapeLeft=\(UIInterfaceOrientationMask.landscapeLeft.rawValue)"
            + " landscapeRight=\(UIInterfaceOrientationMask.landscapeRight.rawValue)"
            + " landscape=\(UIInterfaceOrientationMask.landscape.rawValue)"
            + " all=\(UIInterfaceOrientationMask.all.rawValue)"
            + " allButUpsideDown=\(UIInterfaceOrientationMask.allButUpsideDown.rawValue)")
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        delegateAsked = true
        return delegateMask
    }
}
