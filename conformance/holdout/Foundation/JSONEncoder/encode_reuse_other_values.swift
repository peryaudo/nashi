// SPDX-License-Identifier: Apache-2.0
// One encoder encodes values of different types one after another.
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

func probe_Foundation_JSONEncoder_encode_reuse_other_values(_ r: Recorder) {
    let e = JSONEncoder()
    note(r, "first.") { try e.encode([1, 2]) }
    note(r, "second.") { try e.encode(["k": true]) }
    note(r, "third.") { try e.encode(["x"]) }
}
