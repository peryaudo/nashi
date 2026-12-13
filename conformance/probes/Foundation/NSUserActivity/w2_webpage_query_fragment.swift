// SPDX-License-Identifier: Apache-2.0
// U-W2: a web URL with a query and a fragment.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w2_webpage_query_fragment(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "https://example.com/a?b=1#c")
    r.record("url", a.webpageURL?.absoluteString)
}
