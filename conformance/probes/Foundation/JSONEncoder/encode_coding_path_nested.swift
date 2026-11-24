// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the coding path a value sees below a key and an array index.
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

private struct PathReader: Encodable {
    func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(encoder.codingPath.map { "\($0.stringValue)#\($0.intValue.map { String($0) } ?? "nil")" })
    }
}

func probe_Foundation_JSONEncoder_encode_coding_path_nested(_ r: Recorder) {
    let e = JSONEncoder()
    note(r) { try e.encode(["outer": [PathReader(), PathReader()]]) }
}
