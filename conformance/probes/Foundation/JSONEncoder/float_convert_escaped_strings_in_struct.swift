// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the strings of convertToString that hold a
// quotation mark or a slash are escaped as members of a struct.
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

private struct Reading: Encodable {
    var drift: Double
    var level: Double
}

func probe_Foundation_JSONEncoder_float_convert_escaped_strings_in_struct(_ r: Recorder) {
    let e = JSONEncoder()
    e.nonConformingFloatEncodingStrategy = .convertToString(positiveInfinity: "in/f", negativeInfinity: "-", nan: "n\"a\"n")
    e.outputFormatting = .sortedKeys
    note(r) { try e.encode(Reading(drift: .nan, level: .infinity)) }
}
