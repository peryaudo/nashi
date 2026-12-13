// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_localizedString_forCurrencyCode(_ r: Recorder) {
    let f0: (NSLocale) -> (String) -> String? = NSLocale.localizedString(forCurrencyCode:); _ = f0
    r.record("compiled", true)
}
