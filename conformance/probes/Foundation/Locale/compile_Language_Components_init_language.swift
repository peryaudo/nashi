// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_Components_init_language(_ r: Recorder) {
    let f0: (Locale.Language) -> Locale.Language.Components = Locale.Language.Components.init(language:); _ = f0
    r.record("compiled", true)
}
