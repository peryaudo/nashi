// SPDX-License-Identifier: Apache-2.0
// U-L1: becomeCurrent() once.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l1_become_current(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.becomeCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
