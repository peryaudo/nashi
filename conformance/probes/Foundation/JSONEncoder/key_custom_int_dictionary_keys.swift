// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what the closure gets for an integer key of a dictionary.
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

func probe_Foundation_JSONEncoder_key_custom_int_dictionary_keys(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = .sortedKeys
    e.keyEncodingStrategy = .custom { path in AnyKey(path.map { "\($0.stringValue)#\($0.intValue.map { String($0) } ?? "nil")" }.joined(separator: "|")) }
    note(r) { try e.encode([7: "v"]) }
}
