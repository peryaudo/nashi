// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nstimezone_default_set_then_read_other(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(identifier: "Europe/Paris") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    r.record("identifier", NSTimeZone.default.identifier)
    r.record("equalsSet", NSTimeZone.default == zone)
}
