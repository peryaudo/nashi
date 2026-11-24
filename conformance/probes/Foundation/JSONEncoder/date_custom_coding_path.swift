// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the coding path of the encoder the closure gets.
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

func probe_Foundation_JSONEncoder_date_custom_coding_path(_ r: Recorder) {
    let e = JSONEncoder()
    e.dateEncodingStrategy = .custom { _, encoder in
        var c = encoder.singleValueContainer()
        try c.encode(encoder.codingPath.map { $0.stringValue })
    }
    note(r) { try e.encode(["when": [Date(timeIntervalSince1970: 0), Date(timeIntervalSince1970: 1)]]) }
}
