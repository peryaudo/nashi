// SPDX-License-Identifier: Apache-2.0
// U-W1: webpageURL set to HTTP://EXAMPLE.com/X.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w1_webpage_upper_http(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "HTTP://EXAMPLE.com/X")!
    r.record("url", a.webpageURL?.absoluteString)
}
