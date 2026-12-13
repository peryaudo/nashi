// SPDX-License-Identifier: Apache-2.0
// U-W1: URLs of other schemes made and not assigned to webpageURL.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w1_webpage_rejected_unassigned(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let texts = ["myapp://x", "file:///tmp/x", "ftp://example.com/x", "mailto:someone@example.com", "example.com/x"]
    r.record("schemes", texts.map { URL(string: $0)?.scheme ?? "none" })
    r.record("url", a.webpageURL?.absoluteString)
}
