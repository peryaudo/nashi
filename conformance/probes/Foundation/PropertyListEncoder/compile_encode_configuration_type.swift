// SPDX-License-Identifier: Apache-2.0
// Compile probe: encode(_:configuration:) with the type of a configuration provider.
import Foundation
import ProbeKit

private struct OwnError: Error {}

private struct Scaled: EncodableWithConfiguration {
    typealias EncodingConfiguration = Int
    var value: Double
    func encode(to encoder: any Encoder, configuration: Int) throws {
        if configuration < 0 { throw OwnError() }
        var c = encoder.unkeyedContainer()
        try c.encode(value * Double(configuration))
        try c.encode(configuration)
    }
}

private enum Triple: EncodingConfigurationProviding {
    static var encodingConfiguration: Int { 3 }
}

private enum Quintuple: EncodingConfigurationProviding {
    static var encodingConfiguration: Int { 5 }
}

private enum Negative: EncodingConfigurationProviding {
    static var encodingConfiguration: Int { -1 }
}

private enum MoreNegative: EncodingConfigurationProviding {
    static var encodingConfiguration: Int { -4 }
}

func probe_Foundation_PropertyListEncoder_compile_encode_configuration_type(_ r: Recorder) {
    func call<T: EncodableWithConfiguration, C: EncodingConfigurationProviding>(_ e: PropertyListEncoder, _ v: T, _ c: C.Type) throws -> Data
    where T.EncodingConfiguration == C.EncodingConfiguration {
        try e.encode(v, configuration: c)
    }
    let f: (PropertyListEncoder, Scaled, Triple.Type) throws -> Data = call
    _ = f
    r.record("compiles", true)
}
