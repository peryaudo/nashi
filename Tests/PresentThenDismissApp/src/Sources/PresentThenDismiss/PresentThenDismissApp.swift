// SPDX-License-Identifier: Apache-2.0
import UIKit

// Logs the callbacks of an animated dismissal requested directly after an animated full-screen
// presentation, to the end of the dismissal.
@MainActor
func note(_ line: String) {
    print("NASHI_LAUNCH: \(line)")
    fflush(nil)
}

final class LoggedController: UIViewController {
    let label: String
    var appeared: (() -> Void)?
    init(_ label: String) {
        self.label = label
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { return nil }

    func log(_ event: String, _ animated: Bool? = nil) {
        let loaded = viewIfLoaded
        note([label, event, animated.map { "animated=\($0)" } ?? "-",
              "attached=\(loaded?.superview != nil)", "window=\(loaded?.window != nil)",
              "presenting=\(isBeingPresented)", "dismissing=\(isBeingDismissed)",
              "presented=\((presentedViewController as? LoggedController)?.label ?? "-")",
              "presenter=\((presentingViewController as? LoggedController)?.label ?? "-")"].joined(separator: " "))
    }
    override func loadView() { view = UIView(frame: .zero); log("load") }
    override func viewDidLoad() { super.viewDidLoad(); log("didLoad") }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); log("willAppear", animated) }
    override func viewIsAppearing(_ animated: Bool) { super.viewIsAppearing(animated); log("isAppearing", animated) }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        log("didAppear", animated)
        appeared?()
        appeared = nil
    }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); log("willDisappear", animated) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); log("didDisappear", animated) }
    override func viewWillLayoutSubviews() { super.viewWillLayoutSubviews(); log("willLayout") }
    override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); log("didLayout") }
    override func viewSafeAreaInsetsDidChange() { super.viewSafeAreaInsetsDidChange(); log("safeArea") }
}

@MainActor
func presentThenDismiss(_ a: LoggedController) {
    let b = LoggedController("B")
    b.modalPresentationStyle = .fullScreen
    note("present call")
    a.present(b, animated: true) { b.log("presentCompletion") }
    note("present returned")
    a.dismiss(animated: true) {
        b.log("dismissCompletion")
        // A further turn lets anything that follows the completion be logged first.
        DispatchQueue.main.async {
            DispatchQueue.main.async {
                note("clear=\(a.presentedViewController == nil && b.presentingViewController == nil)")
                print("NASHI_LAUNCH_ACTIVE")
                fflush(nil)
            }
        }
    }
    note("dismiss returned")
}

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        let a = LoggedController("A")
        a.appeared = { [weak a] in
            DispatchQueue.main.async { if let a { presentThenDismiss(a) } }
        }
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = a
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}
