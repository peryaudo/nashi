// SPDX-License-Identifier: Apache-2.0
// U-W3: an https referrer URL.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w3_referrer_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.w")
    a.referrerURL = URL(string: "https://ref.sample.org/list?page=2")
    r.record("referrer", a.referrerURL?.absoluteString)
    r.record("webpage", a.webpageURL?.absoluteString)
}
