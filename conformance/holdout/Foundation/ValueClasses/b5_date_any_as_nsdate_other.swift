// SPDX-License-Identifier: Apache-2.0
// B5: a Date of -9 held as Any cast with as? NSDate.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_b5_date_any_as_nsdate_other(_ r: Recorder) {
    let o: Any = Date(timeIntervalSinceReferenceDate: -9)
    r.record("value", (o as? NSDate)?.timeIntervalSinceReferenceDate)
}
