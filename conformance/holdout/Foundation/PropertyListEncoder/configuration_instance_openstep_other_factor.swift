// SPDX-License-Identifier: Apache-2.0
// encode(_:configuration:) with the format set to openStep, with another value and factor.
import Foundation
import ProbeKit

private struct OwnError: Error {}

// The error of a failed encode: its kind, and for an EncodingError the description and the
// coding path of its context, for a CocoaError its code.
private func noteError(_ r: Recorder, _ body: () throws -> Data) {
    var kind = "none"
    var description: String? = nil
    var path: [String]? = nil
    var code: Int? = nil
    var count: Int? = nil
    do {
        count = try body().count
    } catch let error as EncodingError {
        switch error {
        case .invalidValue(_, let context):
            kind = "invalidValue"
            description = context.debugDescription
            path = context.codingPath.map { $0.stringValue }
        @unknown default:
            kind = "unknownEncodingError"
        }
    } catch let error as CocoaError {
        kind = "cocoa"
        code = error.code.rawValue
    } catch {
        kind = "other"
    }
    r.record("error", kind)
    r.record("debugDescription", description)
    r.record("path", path)
    r.record("code", code)
    r.record("hasOutput", count != nil)
}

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

func probe_Foundation_PropertyListEncoder_configuration_instance_openstep_other_factor(_ r: Recorder) {
    let e = PropertyListEncoder()
    e.outputFormat = .openStep
    noteError(r) { try e.encode(Scaled(value: 2.5), configuration: 4) }
}
