// SPDX-License-Identifier: Apache-2.0
// U-W2: an https URL with a query and an escaped fragment.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w2_webpage_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.w")
    a.webpageURL = URL(string: "https://sample.org/%C3%A9/?k=v&k=w#%20")
    r.record("url", a.webpageURL?.absoluteString)
}
