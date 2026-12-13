// SPDX-License-Identifier: Apache-2.0
// U-W3: referrerURL set to nil after a value.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w3_referrer_nil_after_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.referrerURL = URL(string: "https://example.com/")
    a.referrerURL = nil
    r.record("url", a.referrerURL?.absoluteString)
}
