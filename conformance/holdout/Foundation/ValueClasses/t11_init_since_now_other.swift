// SPDX-License-Identifier: Apache-2.0
// T11: NSDate(timeIntervalSinceNow: -500).timeIntervalSinceNow lies in (-510, -490).
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t11_init_since_now_other(_ r: Recorder) {
    let v = NSDate(timeIntervalSinceNow: -500).timeIntervalSinceNow
    r.record("within", v > -510 && v < -490)
}
