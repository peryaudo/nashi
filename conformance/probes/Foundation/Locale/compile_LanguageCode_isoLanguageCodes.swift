// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_LanguageCode_isoLanguageCodes(_ r: Recorder) {
    let v0: [Locale.LanguageCode] = Locale.LanguageCode.isoLanguageCodes; _ = v0
    r.record("compiled", true)
}
