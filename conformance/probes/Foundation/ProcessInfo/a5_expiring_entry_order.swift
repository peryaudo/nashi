// SPDX-License-Identifier: Apache-2.0
// A5: whether the expiring activity callback is entered within a bounded wait, and its first argument.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a5_expiring_entry_order(_ r: Recorder) {
    final class Box: @unchecked Sendable { var argument: Bool? = nil }
    let box = Box()
    let lock = NSLock()
    let entered = DispatchSemaphore(value: 0)
    ProcessInfo.processInfo.performExpiringActivity(withReason: "probe") { expired in
        lock.lock()
        if box.argument == nil {
            box.argument = expired
            entered.signal()
        }
        lock.unlock()
    }
    let sawEntry = entered.wait(timeout: .now() + 0.6) == .success
    lock.lock()
    let arguments = sawEntry ? box.argument.map { [$0] } ?? [] : []
    lock.unlock()
    r.record("entered_within_wait", sawEntry)
    r.record("first_argument", arguments)
}
