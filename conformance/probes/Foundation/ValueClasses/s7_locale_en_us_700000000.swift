// SPDX-License-Identifier: Apache-2.0
// S7: description(with: Locale(identifier: "en_US")) of the interval 700000000, the default zone Asia/Tokyo.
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

func probe_Foundation_ValueClasses_s7_locale_en_us_700000000(_ r: Recorder) {
    inTokyo(r) {
        r.record("text", nd(700000000).description(with: Locale(identifier: "en_US")))
    }
}
