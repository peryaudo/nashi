// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_marks_before(_ r: Recorder) {
    let a = "a\u{E4}b"
    for id in ["de_DE", "sv_SE", "en_US"] {
        r.record(id, a.compare("az", options: [], range: nil, locale: Locale(identifier: id)).rawValue)
    }
    r.record("noLocale", a.compare("az", options: [], range: nil, locale: nil).rawValue)
}
