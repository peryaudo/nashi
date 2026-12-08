// SPDX-License-Identifier: Apache-2.0
// T11: NSDate(timeIntervalSinceNow: 1000).timeIntervalSinceNow lies in (990, 1010).
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t11_init_since_now(_ r: Recorder) {
    let v = NSDate(timeIntervalSinceNow: 1000).timeIntervalSinceNow
    r.record("within", v > 990 && v < 1010)
}
