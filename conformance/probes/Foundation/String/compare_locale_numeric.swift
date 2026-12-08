// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_numeric(_ r: Recorder) {
    let en = Locale(identifier: "en_US")
    r.record("tenVsTwo", "item10".compare("item2", options: .numeric, range: nil, locale: en).rawValue)
    r.record("plain", "item10".compare("item2", options: [], range: nil, locale: en).rawValue)
    r.record("leadingZeros", "a007".compare("a7", options: .numeric, range: nil, locale: en).rawValue)
    r.record("german", "x9y".compare("x10y", options: .numeric, range: nil, locale: Locale(identifier: "de_DE")).rawValue)
}
