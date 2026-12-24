// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import UserNotifications

// Says which way it stands, by the size it is laid out in, and what was answered.
final class TurnController: UIViewController {
    private let standing = UILabel(frame: CGRect(x: 80, y: 60, width: 240, height: 30))
    private let answer = UILabel(frame: CGRect(x: 80, y: 100, width: 240, height: 30))

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        answer.text = "Not answered"
        view.addSubview(standing)
        view.addSubview(answer)
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.answer.text = granted ? "Notifications allowed" : "Notifications refused"
                print("TurnDemo: granted \(granted)")
                fflush(nil)
            }
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        standing.text = view.bounds.width > view.bounds.height ? "On its side" : "Upright"
    }
}

class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = TurnController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        .all
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))
