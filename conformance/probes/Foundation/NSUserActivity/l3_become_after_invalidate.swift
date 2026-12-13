// SPDX-License-Identifier: Apache-2.0
// U-L3: becomeCurrent() after invalidate().
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l3_become_after_invalidate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.invalidate()
    a.becomeCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
