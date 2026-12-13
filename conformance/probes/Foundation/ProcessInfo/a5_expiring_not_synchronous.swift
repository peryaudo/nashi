// SPDX-License-Identifier: Apache-2.0
// A5: whether the block of performExpiringActivity has run when the call returns.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a5_expiring_not_synchronous(_ r: Recorder) {
    final class Box: @unchecked Sendable { var n = 0 }
    let box = Box()
    let lock = NSLock()
    ProcessInfo.processInfo.performExpiringActivity(withReason: "probe") { _ in lock.lock(); box.n += 1; lock.unlock() }
    lock.lock()
    r.record("ran_at_return", box.n > 0)
    lock.unlock()
    let end = Date().addingTimeInterval(1)
    while Date() < end { _ = RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.02)) }
}
