// SPDX-License-Identifier: Apache-2.0
// U-C4: a set of two activities with equal contents, one inserted twice.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c4_equality_same_contents_in_set(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let b = NSUserActivity(activityType: "com.example.view")
    a.title = "t"
    b.title = "t"
    a.userInfo = ["k": "v"]
    b.userInfo = ["k": "v"]
    let set: Set<NSUserActivity> = [a, b, a]
    r.record("count", set.count)
    r.record("equal", a == b)
}
