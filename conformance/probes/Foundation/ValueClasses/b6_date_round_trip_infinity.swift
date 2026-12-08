// SPDX-License-Identifier: Apache-2.0
// B6: a Date of .infinity to NSDate and back: isNaN and isInfinite on each side. May end the process; alone.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_b6_date_round_trip_infinity(_ r: Recorder) {
    let o = Date(timeIntervalSinceReferenceDate: .infinity) as NSDate
    let back = o as Date
    r.record("nsdate_is_nan", o.timeIntervalSinceReferenceDate.isNaN)
    r.record("nsdate_is_infinite", o.timeIntervalSinceReferenceDate.isInfinite)
    r.record("date_is_nan", back.timeIntervalSinceReferenceDate.isNaN)
    r.record("date_is_infinite", back.timeIntervalSinceReferenceDate.isInfinite)
}
