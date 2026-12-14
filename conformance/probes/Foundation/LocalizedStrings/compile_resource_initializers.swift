// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_compile_resource_initializers(_ r: Recorder) {
    typealias Resource = LocalizedStringResource
    typealias Value = String.LocalizationValue
    typealias Description = Resource.BundleDescription
    let keyAtDescription: (Value, String?, Locale, Description, StaticString?) -> Resource =
        Resource.init(_:table:locale:bundle:comment:)
    let keyAtBundle: (Value, String?, Locale, Bundle, StaticString?) -> Resource =
        Resource.init(_:table:locale:bundle:comment:)
    let defaultAtDescription: (StaticString, Value, String?, Locale, Description, StaticString?) -> Resource =
        Resource.init(_:defaultValue:table:locale:bundle:comment:)
    let defaultAtBundle: (StaticString, Value, String?, Locale, Bundle, StaticString?) -> Resource =
        Resource.init(_:defaultValue:table:locale:bundle:comment:)
    let literal: (String) -> Resource = Resource.init(stringLiteral:)
    let interpolation: (Value.StringInterpolation) -> Resource = Resource.init(stringInterpolation:)
    let decode: (any Decoder) throws -> Resource = Resource.init(from:)
    let equality: (Resource, Resource) -> Bool = Resource.==
    func encode(_ value: Resource, to encoder: any Encoder) throws { try value.encode(to: encoder) }
    _ = (keyAtDescription, keyAtBundle, defaultAtDescription, defaultAtBundle,
         literal, interpolation, decode, equality, encode)
    r.record("compiled", true)
}
