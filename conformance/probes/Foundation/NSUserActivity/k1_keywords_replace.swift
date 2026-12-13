// SPDX-License-Identifier: Apache-2.0
// U-K1: a second assignment of keywords, one of them an empty string.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k1_keywords_replace(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.keywords = ["old", "kept"]
    a.keywords = ["kept", "", "new é"]
    r.record("keywords", a.keywords.sorted())
}
