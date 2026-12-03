// SPDX-License-Identifier: Apache-2.0
// C2: a signal() and a broadcast() given while no thread waits are not kept: a wait(until:) 0.05
// seconds ahead that follows each returns false.
import Foundation
import ProbeKit

func probe_Foundation_Threading_c2_signal_not_kept(_ r: Recorder) {
    let condition = NSCondition()
    condition.lock()
    condition.signal()
    let afterSignal = condition.wait(until: Date(timeIntervalSinceNow: 0.05))
    condition.broadcast()
    let afterBroadcast = condition.wait(until: Date(timeIntervalSinceNow: 0.05))
    condition.unlock()
    r.record("after_signal", afterSignal)
    r.record("after_broadcast", afterBroadcast)
}
