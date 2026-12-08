// SPDX-License-Identifier: Apache-2.0
// B6: a Date of -123.000001 to NSDate and back: the intervals on each side equal the source exactly, and the values.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_b6_date_round_trip_minus_123_other(_ r: Recorder) {
    let t: Double = -123.000001
    let o = Date(timeIntervalSinceReferenceDate: t) as NSDate
    let back = o as Date
    r.record("nsdate_exact", o.timeIntervalSinceReferenceDate == t)
    r.record("date_exact", back.timeIntervalSinceReferenceDate == t)
    r.record("nsdate_value", o.timeIntervalSinceReferenceDate)
}
