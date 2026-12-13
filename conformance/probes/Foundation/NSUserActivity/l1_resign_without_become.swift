// SPDX-License-Identifier: Apache-2.0
// U-L1: resignCurrent() on an activity that never became current.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l1_resign_without_become(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.resignCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
