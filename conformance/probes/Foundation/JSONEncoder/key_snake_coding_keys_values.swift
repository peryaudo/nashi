// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether convertToSnakeCase converts the names a CodingKeys enumeration gives.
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

private struct Item: Encodable {
    var a: Int
    var b: Int
    enum CodingKeys: String, CodingKey {
        case a = "customName"
        case b = "already_snake"
    }
}

func probe_Foundation_JSONEncoder_key_snake_coding_keys_values(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = .sortedKeys
    e.keyEncodingStrategy = .convertToSnakeCase
    note(r) { try e.encode(Item(a: 1, b: 2)) }
}
