// SPDX-License-Identifier: Apache-2.0
// U-E4: needsSave after becoming current and a run-loop spin, with no delegate.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e4_needs_save_current_spin(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.needsSave = true
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.8)
    r.record("needs_save", a.needsSave)
    a.invalidate()
}
