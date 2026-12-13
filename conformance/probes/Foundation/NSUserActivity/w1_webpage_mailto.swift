// SPDX-License-Identifier: Apache-2.0
// U-W1: webpageURL set to mailto:someone@example.com.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w1_webpage_mailto(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "mailto:someone@example.com")!
    r.record("url", a.webpageURL?.absoluteString)
}
