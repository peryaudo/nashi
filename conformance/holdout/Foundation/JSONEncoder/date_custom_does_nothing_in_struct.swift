// SPDX-License-Identifier: Apache-2.0
// A custom closure that encodes nothing, for a date member.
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

private struct Stamp: Encodable {
    var at: Date
}

func probe_Foundation_JSONEncoder_date_custom_does_nothing_in_struct(_ r: Recorder) {
    let e = JSONEncoder()
    e.dateEncodingStrategy = .custom { _, _ in }
    note(r) { try e.encode(Stamp(at: Date(timeIntervalSince1970: 0))) }
}
