// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Currency_identifier(_ r: Recorder) {
    let p0: KeyPath<Locale.Currency, String> = \Locale.Currency.identifier; _ = p0
    r.record("compiled", true)
}
