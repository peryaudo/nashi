// SPDX-License-Identifier: Apache-2.0
// U-K2: title read back after it is set.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k2_title_set(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.title = "Hello"
    r.record("title", a.title)
}
