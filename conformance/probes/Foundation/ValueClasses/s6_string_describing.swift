// SPDX-License-Identifier: Apache-2.0
// S6: String(describing:) of the interval 0 against description, the default zone Asia/Tokyo.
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

func probe_Foundation_ValueClasses_s6_string_describing(_ r: Recorder) {
    inTokyo(r) {
        let d = nd(0)
        r.record("equal", String(describing: d) == d.description)
        r.record("text", String(describing: d))
    }
}
