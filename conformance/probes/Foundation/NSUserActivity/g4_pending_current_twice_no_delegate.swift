// SPDX-License-Identifier: Apache-2.0
// U-G5: needsSave read before a spin, after two becomeCurrent() calls without a delegate.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_g4_pending_current_twice_no_delegate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.becomeCurrent()
    a.becomeCurrent()
    r.record("needs_save", a.needsSave)
    ProbeRunLoop.run(for: 0.8)
    r.record("needs_save_after_spin", a.needsSave)
    a.invalidate()
}
