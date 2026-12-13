// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_localizedString_forLocaleIdentifier(_ r: Recorder) {
    let f0: (NSLocale) -> (String) -> String = NSLocale.localizedString(forLocaleIdentifier:); _ = f0
    r.record("compiled", true)
}
