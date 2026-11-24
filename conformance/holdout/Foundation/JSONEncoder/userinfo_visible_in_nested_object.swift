// SPDX-License-Identifier: Apache-2.0
// A value two objects deep finds the user info.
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

private struct InfoReader: Encodable {
    func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(encoder.userInfo[CodingUserInfoKey(rawValue: "context")!] as? String)
    }
}

func probe_Foundation_JSONEncoder_userinfo_visible_in_nested_object(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "context")!

    let e = JSONEncoder()
    e.userInfo[key] = "deeper"
    note(r) { try e.encode(["a": ["b": InfoReader()]]) }
}
