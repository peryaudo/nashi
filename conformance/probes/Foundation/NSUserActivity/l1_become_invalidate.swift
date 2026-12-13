// SPDX-License-Identifier: Apache-2.0
// U-L1: invalidate() on the current activity.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l1_become_invalidate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.becomeCurrent()
    a.invalidate()
    r.record("returned", true)
    r.record("type", a.activityType)
}
