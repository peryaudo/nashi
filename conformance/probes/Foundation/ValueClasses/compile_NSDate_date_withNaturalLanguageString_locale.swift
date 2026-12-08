// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.date(withNaturalLanguageString:locale:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_date_withNaturalLanguageString_locale(_ r: Recorder) {
    let f: (String, Any?) -> Any? = { NSDate.date(withNaturalLanguageString: $0, locale: $1) }
    _ = f
    r.record("compiled", true)
}
