// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_localized_strings(_ r: Recorder) {
    let receivers: [String] = ["en_US", "fr_FR"]
    for rc in receivers {
        let l = NSLocale(localeIdentifier: rc)
        r.record(rc + ".country", ["GB", "US", "XX", ""].map { l.localizedString(forCountryCode: $0) })
        r.record(rc + ".currency", ["JPY", "USD", "xx"].map { l.localizedString(forCurrencyCode: $0) })
        r.record(rc + ".language", ["zh", "es", "xx"].map { l.localizedString(forLanguageCode: $0) })
        r.record(rc + ".locale", ["fr_FR", "en_US@calendar=japanese", ""].map { l.localizedString(forLocaleIdentifier: $0) })
        r.record(rc + ".script", ["Hant", "Hans", "Zzzz"].map { l.localizedString(forScriptCode: $0) })
        r.record(rc + ".calendar", ["gregorian", "buddhist", "xx"].map { l.localizedString(forCalendarIdentifier: $0) })
        r.record(rc + ".collation", ["phonebook", "xx"].map { l.localizedString(forCollationIdentifier: $0) })
        r.record(rc + ".collator", ["phonebook", "xx"].map { l.localizedString(forCollatorIdentifier: $0) })
        r.record(rc + ".variant", ["POSIX", "xx"].map { l.localizedString(forVariantCode: $0) })
    }
}
