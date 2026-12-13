// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_hasCommonParent_with(_ r: Recorder) {
    let f0: (Locale.Language) -> (Locale.Language) -> Bool = Locale.Language.hasCommonParent(with:); _ = f0
    r.record("compiled", true)
}
