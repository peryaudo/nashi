// SPDX-License-Identifier: Apache-2.0
// U-W3: referrerURL set to mailto:someone@example.com.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w3_referrer_mailto(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.referrerURL = URL(string: "mailto:someone@example.com")!
    r.record("url", a.referrerURL?.absoluteString)
}
