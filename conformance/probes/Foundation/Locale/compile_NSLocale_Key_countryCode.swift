// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_Key_countryCode(_ r: Recorder) {
    let v0: NSLocale.Key = NSLocale.Key.countryCode; _ = v0
    r.record("compiled", true)
}
