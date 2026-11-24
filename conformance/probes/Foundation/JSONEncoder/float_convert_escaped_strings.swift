// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the strings of convertToString are escaped when
// they hold a quotation mark or a slash; here as elements of an array.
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

func probe_Foundation_JSONEncoder_float_convert_escaped_strings(_ r: Recorder) {
    let e = JSONEncoder()
    e.nonConformingFloatEncodingStrategy = .convertToString(positiveInfinity: "in/f", negativeInfinity: "-", nan: "n\"a\"n")
    note(r) { try e.encode([Double.nan, Double.infinity]) }
}
