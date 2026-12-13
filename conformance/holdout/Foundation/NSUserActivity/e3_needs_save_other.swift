// SPDX-License-Identifier: Apache-2.0
// U-E3: needsSave after several assignments.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e3_needs_save_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.e")
    a.userInfo = ["x": 2]
    a.title = "n"
    r.record("needs_save", a.needsSave)
}
