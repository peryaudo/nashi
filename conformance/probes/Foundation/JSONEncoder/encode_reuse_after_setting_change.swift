// SPDX-License-Identifier: Apache-2.0
// A setting changed between two calls applies to the second call only.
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

func probe_Foundation_JSONEncoder_encode_reuse_after_setting_change(_ r: Recorder) {
    let e = JSONEncoder()
    note(r, "before.") { try e.encode([1, 2]) }
    e.outputFormatting = .prettyPrinted
    note(r, "after.") { try e.encode([1, 2]) }
}
