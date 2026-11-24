// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the form of a Decimal.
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

func probe_Foundation_JSONEncoder_encode_decimal(_ r: Recorder) {
    let e = JSONEncoder()
    note(r) { try e.encode([Decimal(string: "3.14", locale: Locale(identifier: "en_US_POSIX")), Decimal(10), Decimal(string: "0.1", locale: Locale(identifier: "en_US_POSIX"))]) }
}
