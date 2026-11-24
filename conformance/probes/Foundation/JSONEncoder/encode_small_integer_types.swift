// SPDX-License-Identifier: Apache-2.0
// Members of the narrow integer types.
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

private struct Small: Encodable {
    var a: Int8
    var b: UInt8
    var c: Int16
    var d: UInt16
}

func probe_Foundation_JSONEncoder_encode_small_integer_types(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = .sortedKeys
    note(r) { try e.encode(Small(a: -128, b: 255, c: -32768, d: 65535)) }
}
