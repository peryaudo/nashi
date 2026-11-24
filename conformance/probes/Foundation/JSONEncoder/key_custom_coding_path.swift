// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the coding path a value sees below a key the
// closure changed holds the original key or the changed one.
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

private struct PathReader: Encodable {
    func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(encoder.codingPath.map { $0.stringValue })
    }
}

private struct Outer: Encodable {
    var outer: PathReader
}

func probe_Foundation_JSONEncoder_key_custom_coding_path(_ r: Recorder) {
    let e = JSONEncoder()
    e.keyEncodingStrategy = .custom { path in AnyKey(path.last!.stringValue.uppercased()) }
    note(r) { try e.encode(Outer(outer: PathReader())) }
}
