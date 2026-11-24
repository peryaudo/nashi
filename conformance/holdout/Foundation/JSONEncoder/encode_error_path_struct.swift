// SPDX-License-Identifier: Apache-2.0
// The coding path of the error for a member of a nested struct.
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

private struct Inner: Encodable {
    var v: Double
}

private struct Outer: Encodable {
    var inner: Inner
}

func probe_Foundation_JSONEncoder_encode_error_path_struct(_ r: Recorder) {
    let e = JSONEncoder()
    note(r) { try e.encode(Outer(inner: Inner(v: .nan))) }
}
