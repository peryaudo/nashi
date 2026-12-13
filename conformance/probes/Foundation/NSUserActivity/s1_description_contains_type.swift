// SPDX-License-Identifier: Apache-2.0
// U-S1: whether the descriptions hold the activity type.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_s1_description_contains_type(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.described")
    r.record("description", a.description.contains("com.example.described"))
    r.record("debug_description", a.debugDescription.contains("com.example.described"))
    r.record("interpolation", "\(a)".contains("com.example.described"))
}
