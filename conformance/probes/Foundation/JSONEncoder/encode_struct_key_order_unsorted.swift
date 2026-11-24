// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the order of keys without sortedKeys, here for members declared out of alphabetical order.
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

private struct Item: Encodable {
    var zeta: Int
    var alpha: Int
    var mid: Int
}

func probe_Foundation_JSONEncoder_encode_struct_key_order_unsorted(_ r: Recorder) {
    let e = JSONEncoder()
    note(r) { try e.encode(Item(zeta: 1, alpha: 2, mid: 3)) }
}
