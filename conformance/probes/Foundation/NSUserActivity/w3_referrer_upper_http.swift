// SPDX-License-Identifier: Apache-2.0
// U-W3: referrerURL set to HTTP://EXAMPLE.com/X.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w3_referrer_upper_http(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.referrerURL = URL(string: "HTTP://EXAMPLE.com/X")!
    r.record("url", a.referrerURL?.absoluteString)
}
