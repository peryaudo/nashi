// SPDX-License-Identifier: Apache-2.0
// U-C2: becomeCurrent() for a type no Info.plist lists.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c2_become_current_unlisted(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.unlisted.type")
    a.becomeCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
