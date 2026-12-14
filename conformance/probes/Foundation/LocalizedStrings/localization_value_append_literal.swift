// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_localization_value_append_literal(_ r: Recorder) {
    let locale = Locale(identifier: "en")
    var interpolation = String.LocalizationValue.StringInterpolation(literalCapacity: 19, interpolationCount: 0)
    interpolation.appendLiteral("nashi.fixture.")
    interpolation.appendLiteral("value")
    let value = String.LocalizationValue(stringInterpolation: interpolation)
    r.record("resolved", String(localized: value, locale: locale))
}
