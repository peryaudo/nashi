// SPDX-License-Identifier: Apache-2.0
// T11: NSDate().timeIntervalSinceNow lies in (-10, 10).
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t11_since_now(_ r: Recorder) {
    let v = NSDate().timeIntervalSinceNow
    r.record("within", v > -10 && v < 10)
}
