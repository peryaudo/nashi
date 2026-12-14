// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_resource_interpolation_initializer(_ r: Recorder) {
    var interpolation = String.LocalizationValue.StringInterpolation(literalCapacity: 22, interpolationCount: 0)
    interpolation.appendLiteral("nashi.fixture.")
    interpolation.appendLiteral("resource")
    var resource = LocalizedStringResource(stringInterpolation: interpolation)
    resource.locale = Locale(identifier: "en")
    r.record("key", resource.key)
    r.record("resolved", String(localized: resource))
}
