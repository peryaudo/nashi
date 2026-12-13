// SPDX-License-Identifier: Apache-2.0
// U-C3: becomeCurrent() and invalidate() on an activity made with init().
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c3_init_no_argument_current(_ r: Recorder) {
    let a = NSUserActivity()
    a.becomeCurrent()
    a.invalidate()
    r.record("returned", true)
    r.record("type", a.activityType)
}
