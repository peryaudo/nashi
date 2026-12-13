// SPDX-License-Identifier: Apache-2.0
// U-K1: keywords emptied after a value.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k1_keywords_assign_empty(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.keywords = ["one"]
    a.keywords = []
    r.record("count", a.keywords.count)
}
