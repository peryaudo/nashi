// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_current_is_per_thread(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var before = -100
        var after = -100
    }
    let box = Box()
    let saved = UITraitCollection.current
    defer { UITraitCollection.current = saved }
    UITraitCollection.current = UITraitCollection(userInterfaceStyle: .light)
    let done = DispatchSemaphore(value: 0)
    let thread = Thread { @Sendable in
        box.before = UITraitCollection.current.userInterfaceStyle.rawValue
        UITraitCollection.current = UITraitCollection(userInterfaceStyle: .dark)
        box.after = UITraitCollection.current.userInterfaceStyle.rawValue
        done.signal()
    }
    thread.start()
    r.record("finished", done.wait(timeout: .now() + 0.5) == .success)
    r.record("otherBeforeSet", box.before)
    r.record("otherAfterSet", box.after)
    r.record("here", UITraitCollection.current.userInterfaceStyle.rawValue)
}
