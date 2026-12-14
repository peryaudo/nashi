// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_compile_localization_value(_ r: Recorder) {
    typealias Value = String.LocalizationValue
    let fromString: (String) -> Value = Value.init(_:)
    let literal: (String) -> Value = Value.init(stringLiteral:)
    let interpolation: (Value.StringInterpolation) -> Value = Value.init(stringInterpolation:)
    let decode: (any Decoder) throws -> Value = Value.init(from:)
    let equality: (Value, Value) -> Bool = Value.==
    let makeInterpolation = Value.StringInterpolation.init(literalCapacity:interpolationCount:)
    let append: (inout Value.StringInterpolation, String) -> Void = { $0.appendLiteral($1) }
    func encode(_ value: Value, to encoder: any Encoder) throws { try value.encode(to: encoder) }
    func acceptsValue<T: Codable & Equatable & ExpressibleByStringInterpolation & Sendable & SendableMetatype>(_: T.Type) {}
    func acceptsInterpolation<T: StringInterpolationProtocol>(_: T.Type) {}
    acceptsValue(Value.self)
    acceptsInterpolation(Value.StringInterpolation.self)
    _ = (fromString, literal, interpolation, decode, equality, makeInterpolation, append, encode)
    r.record("compiled", true)
}
