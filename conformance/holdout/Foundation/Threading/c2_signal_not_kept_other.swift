// SPDX-License-Identifier: Apache-2.0
// C2 with other inputs: two signal() calls and then two broadcast() calls given while no thread
// waits are not kept: a wait(until:) 0.03 seconds ahead that follows each pair returns false.
import Foundation
import ProbeKit

func probe_Foundation_Threading_c2_signal_not_kept_other(_ r: Recorder) {
    let condition = NSCondition()
    condition.lock()
    condition.signal()
    condition.signal()
    let afterSignal = condition.wait(until: Date(timeIntervalSinceNow: 0.03))
    condition.broadcast()
    condition.broadcast()
    let afterBroadcast = condition.wait(until: Date(timeIntervalSinceNow: 0.03))
    condition.unlock()
    r.record("after_signal", afterSignal)
    r.record("after_broadcast", afterBroadcast)
}
