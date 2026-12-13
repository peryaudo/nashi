// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_list_relations(_ r: Recorder) {
    let regions = Locale.Region.isoRegions.map { $0.identifier }
    r.record("regionsEqualCodes", regions == Locale.isoRegionCodes)
    r.record("regionsSortedEqualCodes", regions.sorted() == Locale.isoRegionCodes.sorted())
    let currencies = Locale.Currency.isoCurrencies.map { $0.identifier }
    r.record("currenciesEqualCodes", currencies == Locale.isoCurrencyCodes)
    r.record("currenciesLowercasedEqualCodes", currencies.map { $0.lowercased() } == Locale.isoCurrencyCodes.map { $0.lowercased() })
    let langs = Locale.LanguageCode.isoLanguageCodes.map { $0.identifier }
    r.record("languagesEqualCodes", langs == Locale.isoLanguageCodes)
    r.record("availableHasDuplicates", Set(Locale.availableIdentifiers).count != Locale.availableIdentifiers.count)
    r.record("availableSorted", Locale.availableIdentifiers == Locale.availableIdentifiers.sorted())
    r.record("commonSorted", Locale.commonISOCurrencyCodes == Locale.commonISOCurrencyCodes.sorted())
}
