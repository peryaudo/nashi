// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_characterDirection_forLanguage(_ r: Recorder) {
    let f0: (String) -> Locale.LanguageDirection = Locale.characterDirection(forLanguage:); _ = f0
    r.record("compiled", true)
}
