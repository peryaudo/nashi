// SPDX-License-Identifier: Apache-2.0
// A CGFloat property of an Encodable struct.
import Foundation
import ProbeKit

private func encoded(_ r: Recorder, _ prefix: String = "", _ body: () throws -> Data) {
    var json: String? = nil
    var kind = "none"
    var path: [String] = []
    do {
        json = String(data: try body(), encoding: .utf8)
    } catch let error as EncodingError {
        switch error {
        case .invalidValue(_, let c):
            kind = "invalidValue"
            path = c.codingPath.map { $0.stringValue }
        @unknown default:
            kind = "unknownEncodingError"
        }
    } catch {
        kind = "other"
    }
    r.record(prefix + "json", json)
    r.record(prefix + "error", kind)
    r.record(prefix + "path", path)
}

private struct Size: Encodable {
    let width: CGFloat
    let height: CGFloat?
}

func probe_Foundation_CGFloat_encode_keyed(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = [.sortedKeys]
    encoded(r) { try e.encode(Size(width: 2.5, height: nil)) }
}
