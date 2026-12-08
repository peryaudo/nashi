// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_diacritic_insensitive(_ r: Recorder) {
    r.record("german", "\u{E4}bc".compare("abc", options: .diacriticInsensitive, range: nil, locale: Locale(identifier: "de_DE")).rawValue)
    r.record("swedish", "\u{E4}bc".compare("abc", options: .diacriticInsensitive, range: nil, locale: Locale(identifier: "sv_SE")).rawValue)
    r.record("swedishRing", "\u{E5}bc".compare("abc", options: .diacriticInsensitive, range: nil, locale: Locale(identifier: "sv_SE")).rawValue)
    r.record("both", "\u{C4}bc".compare("abc", options: [.diacriticInsensitive, .caseInsensitive], range: nil, locale: Locale(identifier: "de_DE")).rawValue)
}
