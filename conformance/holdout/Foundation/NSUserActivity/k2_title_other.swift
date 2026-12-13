// SPDX-License-Identifier: Apache-2.0
// U-K2: title set twice and cleared.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k2_title_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.k")
    a.title = "first"
    a.title = "日本 😀"
    r.record("title", a.title)
    a.title = nil
    r.record("cleared", a.title)
}
