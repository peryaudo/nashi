// SPDX-License-Identifier: Apache-2.0
// S9: the deprecated description(withCalendarFormat: "%Y/%m/%d", timeZone: UTC, locale: nil) of the interval 0.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_s9_calendar_format_ymd(_ r: Recorder) {
    r.record("text", nd(0).description(withCalendarFormat: "%Y/%m/%d", timeZone: TimeZone(identifier: "UTC"), locale: nil))
}
