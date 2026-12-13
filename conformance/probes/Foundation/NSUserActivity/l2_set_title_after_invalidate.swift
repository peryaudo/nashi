// SPDX-License-Identifier: Apache-2.0
// U-L2: title set after invalidate().
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_l2_set_title_after_invalidate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.title = "before"
    a.invalidate()
    a.title = "after"
    r.record("title", a.title)
}
