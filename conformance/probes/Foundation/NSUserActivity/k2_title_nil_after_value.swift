// SPDX-License-Identifier: Apache-2.0
// U-K2: title set to nil after a value.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k2_title_nil_after_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.title = "Hello"
    a.title = nil
    r.record("title", a.title)
}
