// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nstimezone_default_fixed_offset(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(secondsFromGMT: -36000) else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    let read = NSTimeZone.default
    r.record("equalsSet", read == zone)
    r.record("secondsFromGMT", read.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: 0)))
}
