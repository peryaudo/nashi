// SPDX-License-Identifier: Apache-2.0
// U-C1: two activities each read their own type.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c1_type_two_activities(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.first")
    let b = NSUserActivity(activityType: "com.example.second")
    r.record("a", a.activityType)
    r.record("b", b.activityType)
}
