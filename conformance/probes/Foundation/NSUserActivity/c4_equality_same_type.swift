// SPDX-License-Identifier: Apache-2.0
// U-C4: two activities made with one type.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c4_equality_same_type(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let b = NSUserActivity(activityType: "com.example.view")
    r.record("equal", a == b)
    r.record("is_equal", a.isEqual(b))
    r.record("same_hash", a.hash == b.hash)
}
