// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a Float is written with its own shortest digits or as the Double it widens to.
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

func probe_Foundation_JSONEncoder_encode_float_values(_ r: Recorder) {
    let e = JSONEncoder()
    note(r) { try e.encode([Float(0.1), Float(3.14), Float(16777216), Float(1.0)]) }
}
