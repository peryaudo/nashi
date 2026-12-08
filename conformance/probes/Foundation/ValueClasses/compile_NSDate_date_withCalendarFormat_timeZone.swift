// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.date(withCalendarFormat:timeZone:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_date_withCalendarFormat_timeZone(_ r: Recorder) {
    // The result type is not named (memo K5).
    let f = { (d: NSDate, z: TimeZone?) in d.date(withCalendarFormat: nil, timeZone: z) }
    _ = f
    r.record("compiled", true)
}
