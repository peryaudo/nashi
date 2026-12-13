// SPDX-License-Identifier: Apache-2.0
// U-E5: needsSave of a clean activity after several assignments.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e5_needs_save_clean_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.e")
    a.needsSave = false
    a.keywords = ["m", "n"]
    a.userInfo = ["x": 7]
    a.title = "other"
    r.record("needs_save", a.needsSave)
}
