// SPDX-License-Identifier: Apache-2.0
// C7: wait(until:) 0.03 seconds ahead with no signal returns false, and not before the limit.
import Foundation
import ProbeKit

func probe_Foundation_Threading_c7_wait_limit_elapsed_other(_ r: Recorder) {
    let condition = NSCondition()
    condition.lock()
    let limit = Date(timeIntervalSinceNow: 0.03)
    let result = condition.wait(until: limit)
    let notBefore = Date() >= limit
    condition.unlock()
    r.record("result", result)
    r.record("returned_not_before_limit", notBefore)
}
