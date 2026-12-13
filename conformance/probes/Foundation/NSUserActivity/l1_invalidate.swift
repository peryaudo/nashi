// SPDX-License-Identifier: Apache-2.0
// U-L1: invalidate() on a new activity.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l1_invalidate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.invalidate()
    r.record("returned", true)
    r.record("type", a.activityType)
}
