// SPDX-License-Identifier: Apache-2.0
// U-E4: needsSave after a spin for an activity that is not current.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e4_needs_save_spin_not_current(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.needsSave = true
    ProbeRunLoop.run(for: 0.8)
    r.record("needs_save", a.needsSave)
    a.invalidate()
}
