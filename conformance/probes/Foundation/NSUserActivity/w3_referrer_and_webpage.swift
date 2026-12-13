// SPDX-License-Identifier: Apache-2.0
// U-W3: the two URLs are stored separately.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w3_referrer_and_webpage(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "https://example.com/page")
    a.referrerURL = URL(string: "https://example.org/from")
    r.record("webpage", a.webpageURL?.absoluteString)
    r.record("referrer", a.referrerURL?.absoluteString)
}
