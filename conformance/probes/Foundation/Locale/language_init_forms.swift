// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_init_forms(_ r: Recorder) {
    r.record("codeScriptRegion", Locale(languageCode: "zh", script: "Hant", languageRegion: "HK").identifier)
    r.record("codeOnly", Locale(languageCode: "en").identifier)
    r.record("nothing", Locale(languageCode: nil, script: nil, languageRegion: nil).identifier)
    r.record("regionOnly", Locale(languageCode: nil, script: nil, languageRegion: "US").identifier)
    r.record("languageComponents", Locale(languageComponents: Locale.Language.Components(identifier: "en-Latn-US")).identifier)
    r.record("componentsOfLocale", Locale.Components(locale: Locale(identifier: "zh-Hant-HK")).languageComponents.languageCode?.identifier)
}
