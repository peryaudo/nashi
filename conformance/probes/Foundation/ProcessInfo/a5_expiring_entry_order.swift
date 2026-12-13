// SPDX-License-Identifier: Apache-2.0
// A5: the order of two events: the block of performExpiringActivity being entered, and performExpiringActivity returning to its caller.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a5_expiring_entry_order(_ r: Recorder) {
    final class Box: @unchecked Sendable { var events: [String] = [] }
    let box = Box()
    let lock = NSLock()
    let entered = DispatchSemaphore(value: 0)
    ProcessInfo.processInfo.performExpiringActivity(withReason: "probe") { _ in
        lock.lock(); box.events.append("entered"); lock.unlock()
        entered.signal()
    }
    lock.lock(); box.events.append("returned"); lock.unlock()
    let sawEntry = entered.wait(timeout: .now() + 0.6) == .success
    lock.lock()
    r.record("entered_within_wait", sawEntry)
    r.record("events", box.events)
    lock.unlock()
}
