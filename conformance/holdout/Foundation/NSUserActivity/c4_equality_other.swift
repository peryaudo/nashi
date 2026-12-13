// SPDX-License-Identifier: Apache-2.0
// U-C4: two activities made with one type, with different titles.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c4_equality_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.edit")
    let b = NSUserActivity(activityType: "org.sample.edit")
    a.title = "one"
    b.title = "two"
    r.record("equal", a == b)
    r.record("not_equal", a != b)
    r.record("count", Set([a, b]).count)
}
