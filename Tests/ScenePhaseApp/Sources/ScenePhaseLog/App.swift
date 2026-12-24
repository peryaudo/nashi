// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit

// docs/spec/SwiftUI/EnvironmentActions.md, Q5: the scene phase of an app that is launched and then
// leaves the active state. Each record is one line of the launch log (oracle/README.md).
func record(_ text: String) {
    print("NASHI_LAUNCH: " + text)
    fflush(nil)
}

@MainActor
func states() -> String {
    let application = UIApplication.shared
    let scene = application.connectedScenes.first.map { String($0.activationState.rawValue) } ?? "none"
    return "app=\(application.applicationState.rawValue) scene=\(scene)"
}

// Observers with a nil queue run inside the posting, so their records stand where the notification was posted.
@MainActor
func logNotifications() {
    let names: [(String, Notification.Name)] = [
        ("sceneWillEnterForeground", UIScene.willEnterForegroundNotification),
        ("sceneDidActivate", UIScene.didActivateNotification),
        ("sceneWillDeactivate", UIScene.willDeactivateNotification),
        ("sceneDidEnterBackground", UIScene.didEnterBackgroundNotification),
    ]
    for (label, name) in names {
        _ = NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { _ in
            MainActor.assumeIsolated { record("notification \(label) \(states())") }
        }
    }
    timeDeparture()
}

// The time from the resignation to the background, to half a second: the log is compared line for line.
@MainActor
func timeDeparture() {
    _ = NotificationCenter.default.addObserver(forName: UIScene.willDeactivateNotification, object: nil, queue: nil) { _ in
        MainActor.assumeIsolated { Departure.resigned = ProcessInfo.processInfo.systemUptime }
    }
    _ = NotificationCenter.default.addObserver(forName: UIScene.didEnterBackgroundNotification, object: nil, queue: nil) { _ in
        MainActor.assumeIsolated {
            guard let resigned = Departure.resigned else { return }
            let seconds = ((ProcessInfo.processInfo.systemUptime - resigned) * 2).rounded() / 2
            record("background after \(seconds) s")
        }
    }
}

@MainActor
final class Departure {
    static var started = false
    static var resigned: TimeInterval?

    // Opening the app's page in Settings leaves the app; the log ends some seconds later.
    static func start() {
        guard !started else { return }
        started = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            MainActor.assumeIsolated {
                _ = UIApplication.shared.beginBackgroundTask(expirationHandler: nil)
                record("opening Settings \(states())")
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    MainActor.assumeIsolated {
                        record("end \(states())")
                        print("NASHI_LAUNCH_ACTIVE")
                        fflush(nil)
                    }
                }
            }
        }
    }
}

struct Content: View {
    @Environment(\.scenePhase) private var phase

    var body: some View {
        let _ = record("view body phase=\(phase) \(states())")
        return Color.white
            .onAppear {
                record("view appear \(states())")
                Departure.start()
            }
            .onChange(of: phase) { old, new in
                record("view change \(old)>\(new) \(states())")
            }
    }
}

@main
struct ScenePhaseLogApp: App {
    @Environment(\.scenePhase) private var phase

    init() {
        MainActor.assumeIsolated { logNotifications() }
    }

    var body: some Scene {
        let _ = record("app body phase=\(phase)")
        return WindowGroup {
            Content()
        }
    }
}
