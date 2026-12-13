// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_characterDirection_forLanguage(_ r: Recorder) {
    let f0: (String) -> NSLocale.LanguageDirection = NSLocale.characterDirection(forLanguage:); _ = f0
    r.record("compiled", true)
}
