// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a change to the formatter after the assignment takes effect.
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

private func formatter(_ format: String, _ seconds: Int = 0) -> DateFormatter {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.calendar = Calendar(identifier: .gregorian)
    f.timeZone = TimeZone(secondsFromGMT: seconds)
    f.dateFormat = format
    return f
}

func probe_Foundation_JSONEncoder_date_formatted_formatter_changed_later(_ r: Recorder) {
    let f = formatter("yyyy")
    let e = JSONEncoder()
    e.dateEncodingStrategy = .formatted(f)
    f.dateFormat = "MM"
    note(r) { try e.encode([Date(timeIntervalSince1970: 0)]) }
}
