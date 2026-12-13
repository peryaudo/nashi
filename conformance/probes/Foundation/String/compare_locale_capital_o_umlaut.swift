// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_capital_o_umlaut(_ r: Recorder) {
    let left = "\u{D6}"
    r.record("noLocale", left.compare("y", locale: nil).rawValue)
    r.record("swedish", left.compare("y", locale: Locale(identifier: "sv_SE")).rawValue)
    r.record("german", left.compare("y", locale: Locale(identifier: "de_DE")).rawValue)
}
