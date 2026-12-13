// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_init_components(_ r: Recorder) {
    let f0: (Locale.Language.Components) -> Locale.Language = Locale.Language.init(components:); _ = f0
    r.record("compiled", true)
}
