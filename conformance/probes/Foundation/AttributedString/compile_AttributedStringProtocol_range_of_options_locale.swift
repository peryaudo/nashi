// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.range(of:options:locale:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_range_of_options_locale(_ r: Recorder)
{
    func check<T: AttributedStringProtocol>(
        _ x: T, _ needle: String, _ options: String.CompareOptions, _ locale: Locale?
    ) -> Range<AttributedString.Index>? {
        x.range(of: needle, options: options, locale: locale)
    }
    r.record("compiled", true)
}
