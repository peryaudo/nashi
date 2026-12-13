// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_numbering_and_region_other(_ r: Recorder) {
    do {
        let locale = Locale(identifier: "fr-CH-u-nu-latn")
        func scalars(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
        r.record("latin decimalSeparator", locale.decimalSeparator.map(scalars))
        r.record("latin groupingSeparator", locale.groupingSeparator.map(scalars))
        r.record("latin signed", scalars(String(format: "%ld|%+d", locale: locale, -70000 as Int, 1000 as Int32)))
        r.record("latin unsigned", scalars(String(format: "%u|%lu", locale: locale, 1000000 as UInt32, 3000000000 as UInt)))
        r.record("latin scientific", scalars(String(format: "%e|%.3E|%g", locale: locale, -98765.25, 0.5, 2500000.0)))
        r.record("latin fixed", scalars(String(format: "%.2f", locale: locale, -4321.125)))
    }
    do {
        let locale = Locale(identifier: "fr-FR-u-rg-chzzzz")
        func scalars(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
        r.record("region decimalSeparator", locale.decimalSeparator.map(scalars))
        r.record("region groupingSeparator", locale.groupingSeparator.map(scalars))
        r.record("region signed", scalars(String(format: "%ld|%+d", locale: locale, -70000 as Int, 1000 as Int32)))
        r.record("region unsigned", scalars(String(format: "%u|%lu", locale: locale, 1000000 as UInt32, 3000000000 as UInt)))
        r.record("region scientific", scalars(String(format: "%e|%.3E|%g", locale: locale, -98765.25, 0.5, 2500000.0)))
        r.record("region fixed", scalars(String(format: "%.2f", locale: locale, -4321.125)))
    }
}
