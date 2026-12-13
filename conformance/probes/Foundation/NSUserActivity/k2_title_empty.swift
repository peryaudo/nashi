// SPDX-License-Identifier: Apache-2.0
// U-K2: title set to an empty string.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k2_title_empty(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.title = ""
    r.record("title", a.title)
}
