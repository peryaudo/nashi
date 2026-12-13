// SPDX-License-Identifier: Apache-2.0
// U-W2: a relative referrer and web URL with an http base.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w2_relative_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.w")
    a.webpageURL = URL(string: "../up", relativeTo: URL(string: "http://sample.org/a/b/")!)
    r.record("absolute", a.webpageURL?.absoluteString)
    r.record("relative", a.webpageURL?.relativeString)
}
