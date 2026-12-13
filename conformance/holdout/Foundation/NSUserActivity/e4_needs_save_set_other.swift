// SPDX-License-Identifier: Apache-2.0
// U-E4: needsSave set twice.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e4_needs_save_set_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.e")
    a.needsSave = true
    a.needsSave = true
    r.record("needs_save", a.needsSave)
}
