// SPDX-License-Identifier: Apache-2.0
import UIKit
import UserNotifications

final class TrialController: UIViewController {
    private let ready = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        ready.frame = CGRect(x: 80, y: 90, width: 240, height: 40)
        view.addSubview(ready)
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("--ask") {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
                DispatchQueue.main.async {
                    self.ready.text = granted ? "Notifications allowed" : "Notifications refused"
                }
            }
        } else if arguments.contains("--delay") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                self.ready.text = "Ready"
            }
        } else {
            ready.text = "Ready"
        }
    }
}

final class TrialDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = TrialController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        [.portrait, .landscapeRight]
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(TrialDelegate.self))
