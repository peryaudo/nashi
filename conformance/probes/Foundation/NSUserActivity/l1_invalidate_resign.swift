// SPDX-License-Identifier: Apache-2.0
// U-L1: resignCurrent() after invalidate().
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l1_invalidate_resign(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.invalidate()
    a.resignCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
