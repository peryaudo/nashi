// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Currency_isISOCurrency(_ r: Recorder) {
    let p0: KeyPath<Locale.Currency, Bool> = \Locale.Currency.isISOCurrency; _ = p0
    r.record("compiled", true)
}
