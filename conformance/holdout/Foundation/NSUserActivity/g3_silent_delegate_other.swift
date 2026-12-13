// SPDX-License-Identifier: Apache-2.0
// U-G3: a silent delegate and needsSave set after becoming current.
import Foundation
import ProbeKit

private final class Silent_g3_silent_delegate_other: NSObject, NSUserActivityDelegate {}

func probe_Foundation_NSUserActivity_g3_silent_delegate_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.g")
    let d = Silent_g3_silent_delegate_other()
    a.delegate = d
    a.becomeCurrent()
    a.needsSave = true
    ProbeRunLoop.run(for: 0.8)
    r.record("kept", a.delegate === d)
    a.invalidate()
}
