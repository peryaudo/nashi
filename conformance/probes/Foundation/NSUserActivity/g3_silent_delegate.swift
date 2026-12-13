// SPDX-License-Identifier: Apache-2.0
// U-G3: a delegate with none of the optional methods.
import Foundation
import ProbeKit

private final class Silent_g3_silent_delegate: NSObject, NSUserActivityDelegate {}

func probe_Foundation_NSUserActivity_g3_silent_delegate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Silent_g3_silent_delegate()
    a.delegate = d
    a.needsSave = true
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.8)
    r.record("returned", true)
    r.record("needs_save", a.needsSave)
    r.record("kept", a.delegate === d)
    a.invalidate()
}
