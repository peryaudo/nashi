// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit

// An app without scenes that opens its page in Settings: the order of the way to the background
// (docs/spec/UIKit/UIApplication.md, "Not probed").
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

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private var opened = false

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        record("did \(states())")
        // Observers with a nil queue run inside the posting, so their records stand where the notification was posted.
        let names = [("didFinishLaunching", UIApplication.didFinishLaunchingNotification),
                     ("didBecomeActive", UIApplication.didBecomeActiveNotification),
                     ("willResignActive", UIApplication.willResignActiveNotification),
                     ("didEnterBackground", UIApplication.didEnterBackgroundNotification),
                     ("willEnterForeground", UIApplication.willEnterForegroundNotification),
                     ("willTerminate", UIApplication.willTerminateNotification)]
        for (label, name) in names {
            _ = NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { notification in
                let object = notification.object as AnyObject?
                let hasInfo = notification.userInfo != nil
                MainActor.assumeIsolated {
                    record("notification \(label) application=\(object === UIApplication.shared) userInfo=\(hasInfo) \(states())")
                }
            }
        }
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        record("applicationDidBecomeActive \(states())")
        guard !opened else { return }
        opened = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            MainActor.assumeIsolated {
                record("opening Settings \(states())")
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!, options: [:]) { result in
                    record("opened \(result) \(states())")
                }
                record("open returned \(states())")
            }
        }
    }

    func applicationWillResignActive(_ application: UIApplication) {
        record("applicationWillResignActive \(states())")
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        record("applicationDidEnterBackground \(states())")
        let task = application.beginBackgroundTask()
        let remaining = application.backgroundTimeRemaining
        record("task invalid=\(task == .invalid) finite=\(remaining.isFinite) greatest=\(remaining == .greatestFiniteMagnitude)")
        // The task keeps the app running while the callbacks that follow arrive.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            MainActor.assumeIsolated {
                record("end \(states())")
                print("NASHI_LAUNCH_ACTIVE")
                fflush(nil)
                application.endBackgroundTask(task)
            }
        }
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        record("applicationWillEnterForeground \(states())")
    }

    func applicationWillTerminate(_ application: UIApplication) {
        record("applicationWillTerminate \(states())")
    }
}
