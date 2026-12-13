// SPDX-License-Identifier: Apache-2.0
// U-W1: an http web URL.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w1_webpage_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.w")
    a.webpageURL = URL(string: "http://sample.org:8080/p")
    r.record("url", a.webpageURL?.absoluteString)
}
