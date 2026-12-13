// SPDX-License-Identifier: Apache-2.0
// U-W4: a browsing activity that carries a web URL and becomes current.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w4_browsing_web_with_url(_ r: Recorder) {
    let a = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
    a.webpageURL = URL(string: "https://example.com/universal")
    a.becomeCurrent()
    r.record("type", a.activityType)
    r.record("webpage", a.webpageURL?.absoluteString)
    a.invalidate()
}
