// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_LanguageCode_isISOLanguage(_ r: Recorder) {
    let p0: KeyPath<Locale.LanguageCode, Bool> = \Locale.LanguageCode.isISOLanguage; _ = p0
    r.record("compiled", true)
}
