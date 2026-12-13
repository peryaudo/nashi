// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_component_case_equality(_ r: Recorder) {
    r.record("languageCode", [Locale.LanguageCode("EN") == Locale.LanguageCode("en"), Locale.LanguageCode("EN").hashValue == Locale.LanguageCode("en").hashValue])
    r.record("script", [Locale.Script("LATN") == Locale.Script("Latn"), Locale.Script("LATN").hashValue == Locale.Script("Latn").hashValue])
    r.record("region", [Locale.Region("us") == Locale.Region("US"), Locale.Region("us").hashValue == Locale.Region("US").hashValue])
    r.record("currency", [Locale.Currency("usd") == Locale.Currency("USD"), Locale.Currency("usd").hashValue == Locale.Currency("USD").hashValue])
    r.record("variant", [Locale.Variant("posix") == Locale.Variant("POSIX")])
    r.record("subdivision", [Locale.Subdivision("USCA") == Locale.Subdivision("usca")])
    r.record("collation", [Locale.Collation("Phonebook") == Locale.Collation("phonebook")])
    r.record("numbering", [Locale.NumberingSystem("LATN") == Locale.NumberingSystem("latn")])
    r.record("measurement", [Locale.MeasurementSystem("Metric") == Locale.MeasurementSystem("metric")])
    let lit: Locale.Region = "us"
    r.record("literal", lit.identifier)
}
