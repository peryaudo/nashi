// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_common_iso_currency_codes(_ r: Recorder) {
    r.record("list", Locale.commonISOCurrencyCodes)
}
