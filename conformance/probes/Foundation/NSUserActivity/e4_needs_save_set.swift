// SPDX-License-Identifier: Apache-2.0
// U-E4: needsSave set to true and then to false.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e4_needs_save_set(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.needsSave = true
    r.record("after_true", a.needsSave)
    a.needsSave = false
    r.record("after_false", a.needsSave)
}
