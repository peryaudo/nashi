// SPDX-License-Identifier: Apache-2.0
// U-C1: activityType read back.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c1_type_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.app.reading-list")
    r.record("type", a.activityType)
    r.record("count", a.activityType.utf8.count)
}
