// SPDX-License-Identifier: Apache-2.0
// U-K1: keywords assigned out of order and read sorted.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k1_keywords_sorted(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.keywords = ["b", "a"]
    r.record("keywords", a.keywords.sorted())
}
