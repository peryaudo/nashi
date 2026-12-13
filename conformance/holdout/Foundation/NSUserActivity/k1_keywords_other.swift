// SPDX-License-Identifier: Apache-2.0
// U-K1: keywords assigned and read sorted.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k1_keywords_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.k")
    a.keywords = ["zeta", "alpha", "Mid"]
    r.record("keywords", a.keywords.sorted())
    r.record("contains", a.keywords.contains("mid"))
}
