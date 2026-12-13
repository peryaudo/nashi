// SPDX-License-Identifier: Apache-2.0
// U-C3: activityType after the deprecated init().
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c3_init_no_argument(_ r: Recorder) {
    let a = NSUserActivity()
    r.record("type", a.activityType)
}
