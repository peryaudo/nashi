// SPDX-License-Identifier: Apache-2.0
// U-E4: needsSave after a spin for an activity that never became current.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e4_needs_save_spin_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.e")
    a.needsSave = true
    ProbeRunLoop.run(for: 0.8)
    r.record("needs_save", a.needsSave)
    a.invalidate()
}
