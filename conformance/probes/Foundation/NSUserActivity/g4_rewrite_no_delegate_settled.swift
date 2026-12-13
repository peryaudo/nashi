// SPDX-License-Identifier: Apache-2.0
// U-G5: needsSave = true before the first save with no delegate; read after the spin.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_g4_rewrite_no_delegate_settled(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.becomeCurrent()
    a.needsSave = true
    ProbeRunLoop.run(for: 0.8)
    r.record("needs_save_after_spin", a.needsSave)
    a.invalidate()
}
