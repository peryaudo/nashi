// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_nil_1970(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(identifier: "America/Los_Angeles") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    let date = Date(timeIntervalSince1970: 0.75)
    r.record("description", date.description(with: nil))
    r.record("sameAsDescription", date.description(with: nil) == date.description)
}
