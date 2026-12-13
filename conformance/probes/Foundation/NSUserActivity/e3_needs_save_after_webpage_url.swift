// SPDX-License-Identifier: Apache-2.0
// U-E3: needsSave of a new activity after setting webpageURL.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_e3_needs_save_after_webpage_url(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "https://example.com/")
    r.record("needs_save", a.needsSave)
}
