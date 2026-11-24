// SPDX-License-Identifier: Apache-2.0
// The closure receives the whole path to the key, as in the documented example.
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

private struct C: Encodable {
    var value: Int
}

private struct B: Encodable {
    var value: Int
    var c: C
}

private struct A: Encodable {
    var value: Int
    var b: B
}

func probe_Foundation_JSONEncoder_key_custom_path_nested(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = .sortedKeys
    e.keyEncodingStrategy = .custom { path in
        path.last!.stringValue == "value" ? AnyKey("a." + path.map { $0.stringValue }.joined(separator: ".")) : path.last!
    }
    note(r) { try e.encode(A(value: 1, b: B(value: 2, c: C(value: 3)))) }
}
