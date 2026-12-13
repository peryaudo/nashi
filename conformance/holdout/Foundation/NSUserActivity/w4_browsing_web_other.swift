// SPDX-License-Identifier: Apache-2.0
// U-W4: a browsing activity with an http URL.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w4_browsing_web_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
    a.webpageURL = URL(string: "http://sample.org/deep/link")
    r.record("type", a.activityType)
    r.record("webpage", a.webpageURL?.absoluteString)
}
