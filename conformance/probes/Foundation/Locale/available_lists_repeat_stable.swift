// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_available_lists_repeat_stable(_ r: Recorder) {
    let a = Locale.NumberingSystem.availableNumberingSystems.map { $0.identifier }
    let b = Locale.NumberingSystem.availableNumberingSystems.map { $0.identifier }
    r.record("numbering_same_order", a == b)
    let c = Locale.Collation.availableCollations.map { $0.identifier }
    let d = Locale.Collation.availableCollations.map { $0.identifier }
    r.record("collations_same_order", c == d)
    let e = Locale.isoRegionCodes
    r.record("region_codes_same_order", e == Locale.isoRegionCodes)
    r.record("currency_codes_same_order", Locale.commonISOCurrencyCodes == Locale.commonISOCurrencyCodes)
}
