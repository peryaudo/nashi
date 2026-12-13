// SPDX-License-Identifier: Apache-2.0
// U-L1: resignCurrent() twice with no becomeCurrent().
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l1_resign_twice_without_become(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.resignCurrent()
    a.resignCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
