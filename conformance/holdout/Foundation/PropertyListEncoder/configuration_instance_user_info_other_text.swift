// SPDX-License-Identifier: Apache-2.0
// encode(_:configuration:) hands the value the user info, with another key, value, and factor.
import Foundation
import ProbeKit

private struct OwnError: Error {}

// What the output is: "binary" when it starts with the bytes of "bplist", otherwise "text". A
// binary output is recorded as the XML that PropertyListSerialization writes for what it reads
// from it, so that the types of the values show as element names.
private func render(_ data: Data) -> (String, String?) {
    if data.starts(with: Array("bplist".utf8)) {
        guard let tree = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let xml = try? PropertyListSerialization.data(fromPropertyList: tree, format: .xml, options: 0)
        else { return ("binary", nil) }
        return ("binary", String(data: xml, encoding: .utf8))
    }
    return ("text", String(data: data, encoding: .utf8))
}

private func note(_ r: Recorder, _ prefix: String = "", _ body: () throws -> Data) {
    var format = "none"
    var text: String? = nil
    var kind = "none"
    var path: [String] = []
    do {
        let rendered = render(try body())
        format = rendered.0
        text = rendered.1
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
    r.record(prefix + "format", format)
    r.record(prefix + "text", text)
    r.record(prefix + "error", kind)
    r.record(prefix + "path", path)
}

private func make(_ format: PropertyListSerialization.PropertyListFormat) -> PropertyListEncoder {
    let e = PropertyListEncoder()
    e.outputFormat = format
    return e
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

private struct Informed: EncodableWithConfiguration {
    typealias EncodingConfiguration = Int
    func encode(to encoder: any Encoder, configuration: Int) throws {
        var c = encoder.unkeyedContainer()
        try c.encode(encoder.userInfo[CodingUserInfoKey(rawValue: "scope")!] as? String ?? "<none>")
        try c.encode(configuration)
    }
}

func probe_Foundation_PropertyListEncoder_configuration_instance_user_info_other_text(_ r: Recorder) {
    let e = make(.xml)
    e.userInfo[CodingUserInfoKey(rawValue: "scope")!] = "pair"
    note(r) { try e.encode(Informed(), configuration: 9) }
}
