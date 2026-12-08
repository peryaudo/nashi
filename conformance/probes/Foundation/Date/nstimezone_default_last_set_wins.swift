// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nstimezone_default_last_set_wins(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let first = TimeZone(identifier: "America/New_York"), let second = TimeZone(identifier: "Europe/London") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = first
    NSTimeZone.default = second
    NSTimeZone.default = second
    r.record("identifier", NSTimeZone.default.identifier)
}
