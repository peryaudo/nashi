// SPDX-License-Identifier: Apache-2.0
// U-L3: becomeCurrent() again after a current activity is invalidated.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l3_become_invalidate_become(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.becomeCurrent()
    a.invalidate()
    a.becomeCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
