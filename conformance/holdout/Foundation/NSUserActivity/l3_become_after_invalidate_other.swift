// SPDX-License-Identifier: Apache-2.0
// U-L3: becomeCurrent() again after a current activity is invalidated.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l3_become_after_invalidate_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.l")
    a.becomeCurrent()
    a.invalidate()
    a.becomeCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
