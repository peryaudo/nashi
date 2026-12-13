// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_localizedString_forScriptCode(_ r: Recorder) {
    let f0: (NSLocale) -> (String) -> String? = NSLocale.localizedString(forScriptCode:); _ = f0
    r.record("compiled", true)
}
