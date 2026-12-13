// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_LanguageCode_init_stringLiteral(_ r: Recorder) {
    let f0: (String) -> Locale.LanguageCode = Locale.LanguageCode.init(stringLiteral:); _ = f0
    r.record("compiled", true)
}
