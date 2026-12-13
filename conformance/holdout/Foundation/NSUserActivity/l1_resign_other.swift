// SPDX-License-Identifier: Apache-2.0
// U-L1: resignCurrent() and invalidate() without becomeCurrent().
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l1_resign_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.l")
    a.resignCurrent()
    a.invalidate()
    a.invalidate()
    a.resignCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
