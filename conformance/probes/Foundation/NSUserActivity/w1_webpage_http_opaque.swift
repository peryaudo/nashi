// SPDX-License-Identifier: Apache-2.0
// U-W1: webpageURL set to http:x, an http URL without a host.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w1_webpage_http_opaque(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "http:x")!
    r.record("url", a.webpageURL?.absoluteString)
}
