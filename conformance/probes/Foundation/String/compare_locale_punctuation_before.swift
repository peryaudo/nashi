// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_punctuation_before(_ r: Recorder) {
    let de = Locale(identifier: "de_DE")
    r.record("hyphen", "co-op".compare("coop", options: [], range: nil, locale: de).rawValue)
    r.record("hyphenReverse", "coop".compare("co-op", options: [], range: nil, locale: de).rawValue)
    r.record("space", "a b".compare("ab", options: [], range: nil, locale: de).rawValue)
    r.record("leadingMark", "\u{301}a".compare("a", options: [], range: nil, locale: de).rawValue)
    r.record("longer", "resume".compare("r\u{E9}sum\u{E9}", options: [], range: nil, locale: de).rawValue)
}
