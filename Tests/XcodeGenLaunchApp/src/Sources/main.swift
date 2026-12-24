// SPDX-License-Identifier: Apache-2.0
import Foundation
import LocalKit
import UIKit

class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view.backgroundColor = .white
        let motto = Bundle.main.object(forInfoDictionaryKey: "DemoMotto") as? String ?? "no motto"
        for (index, text) in [Greeting.text(launchArguments: ProcessInfo.processInfo.arguments), motto].enumerated() {
            let label = UILabel(frame: CGRect(x: 20, y: 100 + 40 * index, width: 300, height: 30))
            label.text = text
            controller.view.addSubview(label)
        }
        window.rootViewController = controller
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))
