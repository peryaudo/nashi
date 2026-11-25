// SPDX-License-Identifier: Apache-2.0
// What the error of encode(_:configuration:) carries of the error the value threw, with another configuration.
import Foundation
import ProbeKit

private struct OwnError: Error {
    var code: Int
}

// What an invalidValue error carries: the description and the coding path of its context and
// which error the context names as the underlying one. For the probe's own error that is the
// number it was made with; for an EncodingError its case and what its context holds in turn;
// for a CocoaError its code.
private func noteUnderlying(_ r: Recorder, _ body: () throws -> Data) {
    var kind = "none"
    var description: String? = nil
    var path: [String]? = nil
    var underlying: String? = nil
    var ownCode: Int? = nil
    var innerDescription: String? = nil
    var innerPath: [String]? = nil
    var innerHasUnderlying: Bool? = nil
    var cocoaCode: Int? = nil
    do {
        _ = try body()
    } catch let error as EncodingError {
        switch error {
        case .invalidValue(_, let context):
            kind = "invalidValue"
            description = context.debugDescription
            path = context.codingPath.map { $0.stringValue }
            if let below = context.underlyingError {
                if let own = below as? OwnError {
                    underlying = "own"
                    ownCode = own.code
                } else if let inner = below as? EncodingError {
                    switch inner {
                    case .invalidValue(_, let innerContext):
                        underlying = "invalidValue"
                        innerDescription = innerContext.debugDescription
                        innerPath = innerContext.codingPath.map { $0.stringValue }
                        innerHasUnderlying = innerContext.underlyingError != nil
                    @unknown default:
                        underlying = "unknownEncodingError"
                    }
                } else if let cocoa = below as? CocoaError {
                    underlying = "cocoa"
                    cocoaCode = cocoa.code.rawValue
                } else {
                    underlying = "other"
                }
            } else {
                underlying = "none"
            }
        @unknown default:
            kind = "unknownEncodingError"
        }
    } catch let own as OwnError {
        kind = "own"
        ownCode = own.code
    } catch {
        kind = "other"
    }
    r.record("error", kind)
    r.record("debugDescription", description)
    r.record("path", path)
    r.record("underlying", underlying)
    r.record("ownCode", ownCode)
    r.record("underlying.debugDescription", innerDescription)
    r.record("underlying.path", innerPath)
    r.record("underlying.hasUnderlyingError", innerHasUnderlying)
    r.record("underlying.cocoaCode", cocoaCode)
}

private func make(_ format: PropertyListSerialization.PropertyListFormat) -> PropertyListEncoder {
    let e = PropertyListEncoder()
    e.outputFormat = format
    return e
}

// Throws its own error with the configuration as its number when that is negative.
private struct Scaled: EncodableWithConfiguration {
    typealias EncodingConfiguration = Int
    var value: Double
    func encode(to encoder: any Encoder, configuration: Int) throws {
        if configuration < 0 { throw OwnError(code: configuration) }
        var c = encoder.unkeyedContainer()
        try c.encode(value * Double(configuration))
    }
}

private enum Negative: EncodingConfigurationProviding {
    static var encodingConfiguration: Int { -6 }
}

func probe_Foundation_PropertyListEncoder_error_underlying_configuration_instance_other_factor(_ r: Recorder) {
    let e = make(.xml)
    noteUnderlying(r) { try e.encode(Scaled(value: 2.5), configuration: -9) }
}
