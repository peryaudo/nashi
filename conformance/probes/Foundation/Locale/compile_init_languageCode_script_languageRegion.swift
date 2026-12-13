// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_init_languageCode_script_languageRegion(_ r: Recorder) {
    let f0: (Locale.LanguageCode?, Locale.Script?, Locale.Region?) -> Locale = Locale.init(languageCode:script:languageRegion:); _ = f0
    r.record("compiled", true)
}
