// SPDX-License-Identifier: Apache-2.0
// U-W3: referrerURL set to file:///tmp/x.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w3_referrer_file(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.referrerURL = URL(string: "file:///tmp/x")!
    r.record("url", a.referrerURL?.absoluteString)
}
