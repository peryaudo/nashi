// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_swedish_a_ring(_ r: Recorder) {
    let left = "\u{E5}"
    r.record("noLocale", left.compare("z", locale: nil).rawValue)
    r.record("swedish", left.compare("z", locale: Locale(identifier: "sv_SE")).rawValue)
    r.record("english", left.compare("z", locale: Locale(identifier: "en_US")).rawValue)
}
