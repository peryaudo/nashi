// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.description(withCalendarFormat:timeZone:locale:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_description_withCalendarFormat_timeZone_locale(_ r: Recorder) {
    let f: (NSDate, String?, TimeZone?, Any?) -> String? = {
        $0.description(withCalendarFormat: $1, timeZone: $2, locale: $3)
    }
    _ = f
    r.record("compiled", true)
}
