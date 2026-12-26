// SPDX-License-Identifier: Apache-2.0
// An app of the item harness/scenario-relaunch: what it keeps when it is ended and launched again,
// and which callbacks come before the end.
import Foundation
import SwiftUI
import UIKit

func record(_ text: String) {
    print("Relaunch: " + text)
    fflush(nil)
}

let countFile = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    .appendingPathComponent("count.txt")

func countInFile() -> Int {
    guard FileManager.default.fileExists(atPath: countFile.path) else { return 0 }
    return Int(try! String(contentsOf: countFile, encoding: .utf8))!
}

struct Counts: View {
    @State private var state = 0
    @State private var defaults = UserDefaults.standard.integer(forKey: "count")
    @State private var file = countInFile()

    var body: some View {
        VStack(spacing: 16) {
            Text("Defaults \(defaults)")
            Text("File \(file)")
            Text("State \(state)")
            Button {
                defaults += 1
                file += 1
                state += 1
                UserDefaults.standard.set(defaults, forKey: "count")
                try! String(file).write(to: countFile, atomically: true, encoding: .utf8)
                record("added defaults \(defaults) file \(file) state \(state)")
            } label: {
                Text("Add").frame(width: 200, height: 60)
            }
        }
        .onAppear { record("shows defaults \(defaults) file \(file) state \(state)") }
    }
}

// The callbacks of leaving and of the end; each record stands where its notification was posted.
@MainActor
func recordEndings() {
    var names: [(String, Notification.Name)] = [
        ("sceneWillDeactivate", UIScene.willDeactivateNotification),
        ("sceneDidEnterBackground", UIScene.didEnterBackgroundNotification),
        ("applicationWillResignActive", UIApplication.willResignActiveNotification),
        ("applicationDidEnterBackground", UIApplication.didEnterBackgroundNotification),
        ("applicationWillTerminate", UIApplication.willTerminateNotification),
    ]
#if canImport(Darwin)
    // Nashi does not declare it (docs/known-gaps/UIKit/SceneLifecycle.md).
    names.append(("sceneDidDisconnect", UIScene.didDisconnectNotification))
#endif
    for (label, name) in names {
        _ = NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { _ in
            record(label)
        }
    }
}

// A UIKit app that hosts the view. It stays upright when the device turns: the recordings of it did not follow a
// turn when it answered all orientations (docs/known-gaps/NashiHost/Orientation.md).
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Counts())
        window.makeKeyAndVisible()
        self.window = window
        return true
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        .portrait
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
record("start")
MainActor.assumeIsolated { recordEndings() }
_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))
