// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_type_LanguageCode(_ r: Recorder) {
    let t0: Locale.LanguageCode.Type = Locale.LanguageCode.self; _ = t0
    r.record("compiled", true)
}
