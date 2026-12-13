// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_localeIdentifier_fromWindowsLocaleCode(_ r: Recorder) {
    let f0: (UInt32) -> String? = NSLocale.localeIdentifier(fromWindowsLocaleCode:); _ = f0
    r.record("compiled", true)
}
