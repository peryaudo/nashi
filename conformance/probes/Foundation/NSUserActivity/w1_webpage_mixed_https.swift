// SPDX-License-Identifier: Apache-2.0
// U-W1: webpageURL set to HtTpS://example.com/x.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w1_webpage_mixed_https(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "HtTpS://example.com/x")!
    r.record("url", a.webpageURL?.absoluteString)
}
