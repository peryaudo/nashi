// SPDX-License-Identifier: Apache-2.0
// U-E3: needsSave of a new activity after becomeCurrent().
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e3_needs_save_after_become_current(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.becomeCurrent()
    r.record("needs_save", a.needsSave)
}
