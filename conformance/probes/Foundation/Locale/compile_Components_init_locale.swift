// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_init_locale(_ r: Recorder) {
    let f0: (Locale) -> Locale.Components = Locale.Components.init(locale:); _ = f0
    r.record("compiled", true)
}
