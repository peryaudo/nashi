// SPDX-License-Identifier: Apache-2.0
// T22: Thread.sleep(forTimeInterval: 0), Thread.sleep(forTimeInterval: -1), Thread.sleep(until:
// Date.distantPast), Thread.sleep(forTimeInterval: 0.01) return.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t22_sleep_returns(_ r: Recorder) {
    var returned: [Bool] = []
    Thread.sleep(forTimeInterval: 0)
    returned.append(true)
    Thread.sleep(forTimeInterval: -1)
    returned.append(true)
    Thread.sleep(until: Date.distantPast)
    returned.append(true)
    Thread.sleep(forTimeInterval: 0.01)
    returned.append(true)
    r.record("returned", returned)
}
