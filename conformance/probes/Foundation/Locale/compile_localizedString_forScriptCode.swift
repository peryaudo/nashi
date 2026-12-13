// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_localizedString_forScriptCode(_ r: Recorder) {
    let f0: (Locale) -> (String) -> String? = Locale.localizedString(forScriptCode:); _ = f0
    r.record("compiled", true)
}
