// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_Components_init_identifier(_ r: Recorder) {
    let f0: (String) -> Locale.Language.Components = Locale.Language.Components.init(identifier:); _ = f0
    r.record("compiled", true)
}
