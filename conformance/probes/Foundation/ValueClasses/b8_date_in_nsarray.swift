// SPDX-License-Identifier: Apache-2.0
// B8: [date] as NSArray of a Date: the element is NSDate, and its interval.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_b8_date_in_nsarray(_ r: Recorder) {
    let a = [Date(timeIntervalSinceReferenceDate: 6)] as NSArray
    r.record("is_nsdate", a.object(at: 0) is NSDate)
    r.record("value", (a.object(at: 0) as? NSDate)?.timeIntervalSinceReferenceDate)
}
