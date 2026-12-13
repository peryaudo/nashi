// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_special_language_codes(_ r: Recorder) {
    r.record("multiple", Locale.LanguageCode.multiple.identifier)
    r.record("unavailable", Locale.LanguageCode.unavailable.identifier)
    r.record("uncoded", Locale.LanguageCode.uncoded.identifier)
    r.record("unidentified", Locale.LanguageCode.unidentified.identifier)
    r.record("regionUnknown", Locale.Region.unknown.identifier)
    r.record("regionWorld", Locale.Region.world.identifier)
    r.record("regionLatinAmerica", Locale.Region.latinAmerica.identifier)
    r.record("scriptUnknown", Locale.Script.unknown.identifier)
    r.record("currencyUnknown", Locale.Currency.unknown.identifier)
    r.record("variantPosix", Locale.Variant.posix.identifier)
    r.record("measurement", [Locale.MeasurementSystem.metric.identifier, Locale.MeasurementSystem.us.identifier, Locale.MeasurementSystem.uk.identifier])
    r.record("collation", [Locale.Collation.standard.identifier, Locale.Collation.searchRules.identifier])
}
