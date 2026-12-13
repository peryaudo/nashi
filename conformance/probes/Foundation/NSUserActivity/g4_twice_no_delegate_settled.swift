// SPDX-License-Identifier: Apache-2.0
// U-G5: needsSave after a spin, for two becomeCurrent() calls without a delegate.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_g4_twice_no_delegate_settled(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.becomeCurrent()
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.8)
    r.record("needs_save_after_spin", a.needsSave)
    a.invalidate()
}
