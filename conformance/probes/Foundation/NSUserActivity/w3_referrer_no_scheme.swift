// SPDX-License-Identifier: Apache-2.0
// U-W3: referrerURL set to example.com/x.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w3_referrer_no_scheme(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.referrerURL = URL(string: "example.com/x")!
    r.record("url", a.referrerURL?.absoluteString)
}
