// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private final class LifeCycleLog {
    var names: [String] = []
}

@MainActor
private func observeLifeCycle(_ log: LifeCycleLog) -> [any NSObjectProtocol] {
    let watched = [UIApplication.didEnterBackgroundNotification, UIApplication.willEnterForegroundNotification,
                   UIApplication.willResignActiveNotification, UIApplication.didBecomeActiveNotification,
                   UIApplication.willTerminateNotification]
    return watched.map { name in
        NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { note in
            let posted = note.name.rawValue
            MainActor.assumeIsolated { log.names.append(posted) }
        }
    }
}

@MainActor
func probe_UIKit_UIApplication_open_unknown_scheme_posts_no_life_cycle(_ r: Recorder) {
    let log = LifeCycleLog()
    let tokens = observeLifeCycle(log)
    defer { tokens.forEach { NotificationCenter.default.removeObserver($0) } }
    UIApplication.shared.open(URL(string: "nashi-nobody://item/1")!, options: [:], completionHandler: nil)
    ProbeRunLoop.run(for: 0.3)
    r.record("posted", log.names)
}
