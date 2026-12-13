// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_init_languageCode_script_region(_ r: Recorder) {
    let f0: (Locale.LanguageCode?, Locale.Script?, Locale.Region?) -> Locale.Language = Locale.Language.init(languageCode:script:region:); _ = f0
    r.record("compiled", true)
}
