// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit

// An app without scenes, with the older launch method alone, that opens its page in Settings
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

    // The observers are registered here, so that the log arrives whether or not the launch method is called.
    override init() {
        super.init()
        record("delegate init \(states())")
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
    }

    func applicationDidFinishLaunching(_ application: UIApplication) {
        record("applicationDidFinishLaunching \(states())")
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        self.window = window
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        record("applicationDidBecomeActive \(states())")
        guard !opened else { return }
        opened = true
        // The first task of the process.
        let first = application.beginBackgroundTask(expirationHandler: nil)
        record("first task rawValue=\(first.rawValue)")
        application.endBackgroundTask(first)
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
