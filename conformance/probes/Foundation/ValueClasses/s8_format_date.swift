// SPDX-License-Identifier: Apache-2.0
// S8: String(format: "%@") of an NSDate against its description, the default zone Asia/Tokyo.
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

func probe_Foundation_ValueClasses_s8_format_date(_ r: Recorder) {
    inTokyo(r) {
        let d = nd(0)
        let s = String(format: "%@", d)
        r.record("equal", s == d.description)
        r.record("text", s)
    }
}
