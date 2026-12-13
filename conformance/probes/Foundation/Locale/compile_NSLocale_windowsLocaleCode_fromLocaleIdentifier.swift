// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_windowsLocaleCode_fromLocaleIdentifier(_ r: Recorder) {
    let f0: (String) -> UInt32 = NSLocale.windowsLocaleCode(fromLocaleIdentifier:); _ = f0
    r.record("compiled", true)
}
