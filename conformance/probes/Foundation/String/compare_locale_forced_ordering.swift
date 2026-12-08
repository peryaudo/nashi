// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_forced_ordering(_ r: Recorder) {
    let en = Locale(identifier: "en_US")
    r.record("caseEqual", "a".compare("A", options: .caseInsensitive, range: nil, locale: en).rawValue)
    r.record("caseForced", "a".compare("A", options: [.caseInsensitive, .forcedOrdering], range: nil, locale: en).rawValue)
    r.record("caseForcedReverse", "A".compare("a", options: [.caseInsensitive, .forcedOrdering], range: nil, locale: en).rawValue)
    r.record("diacriticForced", "e".compare("e\u{301}", options: [.diacriticInsensitive, .forcedOrdering], range: nil, locale: en).rawValue)
    r.record("identical", "abc".compare("abc", options: .forcedOrdering, range: nil, locale: en).rawValue)
}
