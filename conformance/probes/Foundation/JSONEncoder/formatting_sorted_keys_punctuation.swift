// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: how sortedKeys orders an underscore, a hyphen, a space, and letters.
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

private struct Fields: Encodable {
    var names: [String]
    func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: AnyKey.self)
        for (i, n) in names.enumerated() { try c.encode(i, forKey: AnyKey(n)) }
    }
}

func probe_Foundation_JSONEncoder_formatting_sorted_keys_punctuation(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = .sortedKeys
    note(r) { try e.encode(Fields(names: ["a_b", "a-b", "a b", "aB", "ab"])) }
}
