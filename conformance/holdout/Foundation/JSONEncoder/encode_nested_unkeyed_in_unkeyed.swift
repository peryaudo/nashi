// SPDX-License-Identifier: Apache-2.0
// Unkeyed containers nested in an unkeyed container.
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

private struct Tree: Encodable {
    func encode(to encoder: any Encoder) throws {
        var c = encoder.unkeyedContainer()
        var a = c.nestedUnkeyedContainer()
        try a.encode("in")
        var b = a.nestedUnkeyedContainer()
        try b.encode(false)
        try c.encode("out")
    }
}

func probe_Foundation_JSONEncoder_encode_nested_unkeyed_in_unkeyed(_ r: Recorder) {
    let e = JSONEncoder()
    note(r) { try e.encode(Tree()) }
}
