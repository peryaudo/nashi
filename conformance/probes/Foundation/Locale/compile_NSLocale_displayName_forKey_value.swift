// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_displayName_forKey_value(_ r: Recorder) {
    let f0: (NSLocale) -> (NSLocale.Key, Any) -> String? = NSLocale.displayName(forKey:value:); _ = f0
    r.record("compiled", true)
}
