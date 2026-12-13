// SPDX-License-Identifier: Apache-2.0
// U-E3: needsSave of a new activity after setting keywords.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e3_needs_save_after_keywords(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.keywords = ["k"]
    r.record("needs_save", a.needsSave)
}
