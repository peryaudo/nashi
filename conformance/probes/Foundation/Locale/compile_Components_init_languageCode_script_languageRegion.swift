// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_init_languageCode_script_languageRegion(_ r: Recorder) {
    let f0: (Locale.LanguageCode?, Locale.Script?, Locale.Region?) -> Locale.Components = Locale.Components.init(languageCode:script:languageRegion:); _ = f0
    r.record("compiled", true)
}
