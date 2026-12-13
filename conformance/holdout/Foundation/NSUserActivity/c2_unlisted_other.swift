// SPDX-License-Identifier: Apache-2.0
// U-C2: becomeCurrent() and resignCurrent() for an unlisted type.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c2_unlisted_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "net.sample.unlisted")
    a.becomeCurrent()
    a.resignCurrent()
    r.record("returned", true)
    r.record("type", a.activityType)
}
