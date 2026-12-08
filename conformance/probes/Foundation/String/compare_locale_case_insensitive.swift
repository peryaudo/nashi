// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_case_insensitive(_ r: Recorder) {
    let de = Locale(identifier: "de_DE")
    r.record("equal", "Stra\u{DF}e".compare("STRASSE", options: .caseInsensitive, range: nil, locale: de).rawValue)
    r.record("letters", "Apple".compare("apple", options: .caseInsensitive, range: nil, locale: de).rawValue)
    r.record("order", "apple".compare("Banana", options: .caseInsensitive, range: nil, locale: de).rawValue)
    r.record("sensitive", "apple".compare("Apple", options: [], range: nil, locale: de).rawValue)
}
