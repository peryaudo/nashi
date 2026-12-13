// SPDX-License-Identifier: Apache-2.0
// U-W1: webpageURL set to file:///tmp/x.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w1_webpage_file(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "file:///tmp/x")!
    r.record("url", a.webpageURL?.absoluteString)
}
