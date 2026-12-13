// SPDX-License-Identifier: Apache-2.0
// U-W1: webpageURL set to myapp://x.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w1_webpage_custom(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "myapp://x")!
    r.record("url", a.webpageURL?.absoluteString)
}
