// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_lists(_ r: Recorder) {
    r.record("available", NSLocale.availableLocaleIdentifiers == Locale.availableIdentifiers)
    r.record("isoCountry", NSLocale.isoCountryCodes == Locale.isoRegionCodes)
    r.record("isoLanguage", NSLocale.isoLanguageCodes == Locale.isoLanguageCodes)
    r.record("isoCurrency", NSLocale.isoCurrencyCodes == Locale.isoCurrencyCodes)
    r.record("commonCurrency", NSLocale.commonISOCurrencyCodes == Locale.commonISOCurrencyCodes)
    r.record("counts", [NSLocale.availableLocaleIdentifiers.count, NSLocale.isoCountryCodes.count, NSLocale.isoLanguageCodes.count, NSLocale.isoCurrencyCodes.count, NSLocale.commonISOCurrencyCodes.count])
}
