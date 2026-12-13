// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_run_lengths(_ r: Recorder) {
    let identifiers = ["en_US", "es_ES", "pl_PL", "pt_PT", "hi_IN", "kok_Deva_IN"]
    let values = [123, 1234, 12345, 12345678, 1234567890123]
    for identifier in identifiers {
        let locale = Locale(identifier: identifier)
        r.record(identifier, values.map { String(format: "%ld", locale: locale, $0) })
    }
}
