// SPDX-License-Identifier: Apache-2.0
// U-W1: webpageURL set to nil after a value.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w1_webpage_nil_after_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "https://example.com/")
    a.webpageURL = nil
    r.record("url", a.webpageURL?.absoluteString)
}
