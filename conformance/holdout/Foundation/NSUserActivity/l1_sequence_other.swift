// SPDX-License-Identifier: Apache-2.0
// U-L1: becomeCurrent(), resignCurrent(), invalidate() in turn.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l1_sequence_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.l")
    a.becomeCurrent()
    a.resignCurrent()
    a.invalidate()
    r.record("returned", true)
    r.record("type", a.activityType)
}
