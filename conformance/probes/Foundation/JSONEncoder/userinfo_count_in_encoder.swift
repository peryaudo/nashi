// SPDX-License-Identifier: Apache-2.0
// The encoder a value sees holds exactly the entries that were stored.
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

private struct InfoCounter: Encodable {
    func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(encoder.userInfo.count)
    }
}

func probe_Foundation_JSONEncoder_userinfo_count_in_encoder(_ r: Recorder) {
    let e = JSONEncoder()
    e.userInfo[CodingUserInfoKey(rawValue: "a")!] = 1
    e.userInfo[CodingUserInfoKey(rawValue: "b")!] = 2
    note(r) { try e.encode(InfoCounter()) }
}
