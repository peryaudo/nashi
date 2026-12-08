// SPDX-License-Identifier: Apache-2.0
// S5: description of the interval -6e16 (bracket of the bound where the text turns empty), the default zone Asia/Tokyo.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

/// Runs body with NSTimeZone.default set to Asia/Tokyo and restores the earlier zone after it.
private func inTokyo(_ r: Recorder, _ body: () -> Void) {
    guard let zone = TimeZone(identifier: "Asia/Tokyo") else {
        r.record("zone", "missing")
        return
    }
    let saved = NSTimeZone.default
    NSTimeZone.default = zone
    body()
    NSTimeZone.default = saved
}

func probe_Foundation_ValueClasses_s5_bound_minus_6e16(_ r: Recorder) {
    inTokyo(r) {
        r.record("description", nd(-6e16).description)
    }
}
