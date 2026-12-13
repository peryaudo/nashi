// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_LanguageCode_unidentified(_ r: Recorder) {
    let v0: Locale.LanguageCode = Locale.LanguageCode.unidentified; _ = v0
    r.record("compiled", true)
}
