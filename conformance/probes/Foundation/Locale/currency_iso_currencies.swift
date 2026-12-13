// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_currency_iso_currencies(_ r: Recorder) {
    r.record("list", Locale.Currency.isoCurrencies.map { $0.identifier })
}
