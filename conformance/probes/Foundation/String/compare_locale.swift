// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale(_ r: Recorder) {
    let left = "\u{E4}"
    r.record("noLocale", left.compare("z", locale: nil).rawValue)
    r.record("german", left.compare("z", locale: Locale(identifier: "de_DE")).rawValue)
    r.record("swedish", left.compare("z", locale: Locale(identifier: "sv_SE")).rawValue)
}
