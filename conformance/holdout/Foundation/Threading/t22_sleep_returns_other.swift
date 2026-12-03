// SPDX-License-Identifier: Apache-2.0
// T22: Thread.sleep(forTimeInterval: 0.02), Thread.sleep(until: Date(timeIntervalSinceNow: -5)),
// Thread.sleep(forTimeInterval: -0.5) return.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t22_sleep_returns_other(_ r: Recorder) {
    var returned: [Bool] = []
    Thread.sleep(forTimeInterval: 0.02)
    returned.append(true)
    Thread.sleep(until: Date(timeIntervalSinceNow: -5))
    returned.append(true)
    Thread.sleep(forTimeInterval: -0.5)
    returned.append(true)
    r.record("returned", returned)
}
