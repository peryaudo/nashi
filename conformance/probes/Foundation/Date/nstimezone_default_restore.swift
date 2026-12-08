// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nstimezone_default_restore(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let zone = TimeZone(identifier: "Pacific/Chatham") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = zone
    NSTimeZone.default = saved
    r.record("restoredEqualsSaved", NSTimeZone.default == saved)
    r.record("restoredIdentifierEqualsSaved", NSTimeZone.default.identifier == saved.identifier)
}
