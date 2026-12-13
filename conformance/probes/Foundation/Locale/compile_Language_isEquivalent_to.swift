// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_isEquivalent_to(_ r: Recorder) {
    let f0: (Locale.Language) -> (Locale.Language) -> Bool = Locale.Language.isEquivalent(to:); _ = f0
    r.record("compiled", true)
}
