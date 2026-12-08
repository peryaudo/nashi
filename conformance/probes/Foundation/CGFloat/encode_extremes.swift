// SPDX-License-Identifier: Apache-2.0
// The greatest finite value and the least nonzero value.
import Foundation
import ProbeKit

private func encoded(_ r: Recorder, _ prefix: String = "", _ body: () throws -> Data) {
    var json: String? = nil
    var kind = "none"
    var path: [String] = []
    do {
        json = String(data: try body(), encoding: .utf8)
    } catch let error as EncodingError {
        switch error {
        case .invalidValue(_, let c):
            kind = "invalidValue"
            path = c.codingPath.map { $0.stringValue }
        @unknown default:
            kind = "unknownEncodingError"
        }
    } catch {
        kind = "other"
    }
    r.record(prefix + "json", json)
    r.record(prefix + "error", kind)
    r.record(prefix + "path", path)
}

func probe_Foundation_CGFloat_encode_extremes(_ r: Recorder) {
    encoded(r) { try JSONEncoder().encode([CGFloat.greatestFiniteMagnitude, CGFloat.leastNonzeroMagnitude]) }
}
