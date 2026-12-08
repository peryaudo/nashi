// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.date(withNaturalLanguageString:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_date_withNaturalLanguageString(_ r: Recorder) {
    let f: (String) -> Any? = { NSDate.date(withNaturalLanguageString: $0) }
    _ = f
    r.record("compiled", true)
}
