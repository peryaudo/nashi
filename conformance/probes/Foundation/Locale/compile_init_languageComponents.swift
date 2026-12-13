// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_init_languageComponents(_ r: Recorder) {
    let f0: (Locale.Language.Components) -> Locale = Locale.init(languageComponents:); _ = f0
    r.record("compiled", true)
}
