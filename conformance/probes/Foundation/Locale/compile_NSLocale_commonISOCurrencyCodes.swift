// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_commonISOCurrencyCodes(_ r: Recorder) {
    let v0: [String] = NSLocale.commonISOCurrencyCodes; _ = v0
    r.record("compiled", true)
}
