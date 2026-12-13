// SPDX-License-Identifier: Apache-2.0
// U-W2: a relative URL with an https base.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w2_webpage_relative(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "page?x=1", relativeTo: URL(string: "https://example.com/dir/")!)
    r.record("absolute", a.webpageURL?.absoluteString)
    r.record("relative", a.webpageURL?.relativeString)
    r.record("base", a.webpageURL?.baseURL?.absoluteString)
}
