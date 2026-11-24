// SPDX-License-Identifier: Apache-2.0
// Nested keyed and unkeyed containers become nested objects and arrays.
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

private struct Tree: Encodable {
    func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: AnyKey.self)
        var o = c.nestedContainer(keyedBy: AnyKey.self, forKey: AnyKey("object"))
        try o.encode(1, forKey: AnyKey("x"))
        var a = c.nestedUnkeyedContainer(forKey: AnyKey("array"))
        try a.encode(2)
        var inner = a.nestedContainer(keyedBy: AnyKey.self)
        try inner.encode(3, forKey: AnyKey("y"))
    }
}

func probe_Foundation_JSONEncoder_encode_nested_containers(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = .sortedKeys
    note(r) { try e.encode(Tree()) }
}
