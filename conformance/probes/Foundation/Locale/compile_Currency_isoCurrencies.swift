// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Currency_isoCurrencies(_ r: Recorder) {
    let v0: [Locale.Currency] = Locale.Currency.isoCurrencies; _ = v0
    r.record("compiled", true)
}
