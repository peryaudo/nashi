// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_swedish_o(_ r: Recorder) {
    let left = "\u{F6}"
    r.record("noLocale", left.compare("z", locale: nil).rawValue)
    r.record("swedish", left.compare("z", locale: Locale(identifier: "sv_SE")).rawValue)
}
