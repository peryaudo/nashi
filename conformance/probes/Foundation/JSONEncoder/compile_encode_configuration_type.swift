// SPDX-License-Identifier: Apache-2.0
// Compile probe: encode(_:configuration:) with the type of a configuration provider.
import Foundation
import ProbeKit

private struct OwnError: Error {}

private func note(_ r: Recorder, _ prefix: String = "", _ body: () throws -> Data) {
    var json: String? = nil
    var kind = "none"
    var path: [String] = []
    do {
        json = String(data: try body(), encoding: .utf8)
    } catch let error as EncodingError {
        switch error {
        case .invalidValue(_, let context):
            kind = "invalidValue"
            path = context.codingPath.map { $0.stringValue }
        @unknown default:
            kind = "unknownEncodingError"
        }
    } catch is OwnError {
        kind = "own"
    } catch {
        kind = "other"
    }
    r.record(prefix + "json", json)
    r.record(prefix + "error", kind)
    r.record(prefix + "path", path)
}

private struct AnyKey: CodingKey {
    var stringValue: String
    var intValue: Int?
    init(_ string: String, _ int: Int? = nil) {
        stringValue = string
        intValue = int
    }
    init?(stringValue: String) { self.init(stringValue) }
    init?(intValue: Int) { self.init(String(intValue), intValue) }
}

private struct Scaled: EncodableWithConfiguration {
    typealias EncodingConfiguration = Int
    var value: Double
    func encode(to encoder: any Encoder, configuration: Int) throws {
        if configuration < 0 { throw OwnError() }
        var c = encoder.container(keyedBy: AnyKey.self)
        try c.encode(value * Double(configuration), forKey: AnyKey("scaled"))
        try c.encode(configuration, forKey: AnyKey("factor"))
    }
}

private enum Triple: EncodingConfigurationProviding {
    static var encodingConfiguration: Int { 3 }
}

private enum Negative: EncodingConfigurationProviding {
    static var encodingConfiguration: Int { -1 }
}

func probe_Foundation_JSONEncoder_compile_encode_configuration_type(_ r: Recorder) {
    func call<T: EncodableWithConfiguration, C: EncodingConfigurationProviding>(_ e: JSONEncoder, _ v: T, _ c: C.Type) throws -> Data
    where T.EncodingConfiguration == C.EncodingConfiguration {
        try e.encode(v, configuration: c)
    }
    let f: (JSONEncoder, Scaled, Triple.Type) throws -> Data = call
    _ = f
    r.record("compiles", true)
}
