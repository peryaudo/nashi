// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_list_membership(_ r: Recorder) {
    let avail = Locale.availableIdentifiers
    for s in ["en_US", "en_US_POSIX", "root", "zh_Hant_HK", "es_419", "en-US", ""] { r.record("avail:" + s, avail.contains(s)) }
    let regions = Locale.isoRegionCodes
    for s in ["US", "001", "EU", "ZZ", "QO", "us"] { r.record("region:" + s, regions.contains(s)) }
    let langs = Locale.isoLanguageCodes
    for s in ["en", "eng", "mul", "und", "haw", "EN"] { r.record("lang:" + s, langs.contains(s)) }
    let cur = Locale.isoCurrencyCodes
    for s in ["USD", "XXX", "XTS", "ZWD", "usd", "STD"] { r.record("cur:" + s, cur.contains(s)) }
    let common = Locale.commonISOCurrencyCodes
    for s in ["AED", "AUD", "BZD", "DKK", "EUR", "GBP", "JPY", "KES", "MXN", "OMR", "STD", "USD", "XCD", "ZWD", "XXX"] { r.record("common:" + s, common.contains(s)) }
}
