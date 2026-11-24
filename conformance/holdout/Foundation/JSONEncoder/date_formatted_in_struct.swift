// SPDX-License-Identifier: Apache-2.0
// formatted(_:) for a date member.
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

private struct Stamp: Encodable {
    var at: Date
}

func probe_Foundation_JSONEncoder_date_formatted_in_struct(_ r: Recorder) {
    let e = JSONEncoder()
    e.dateEncodingStrategy = .formatted(formatter("yyyyMMdd"))
    note(r) { try e.encode(Stamp(at: Date(timeIntervalSince1970: 0))) }
}
