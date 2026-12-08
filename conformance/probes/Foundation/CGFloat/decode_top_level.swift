// SPDX-License-Identifier: Apache-2.0
// A CGFloat as the top-level JSON value.
import Foundation
import ProbeKit

private func kindOf(_ error: Error) -> (String, [String]) {
    guard let e = error as? DecodingError else { return ("other", []) }
    switch e {
    case .typeMismatch(_, let c): return ("typeMismatch", c.codingPath.map { $0.stringValue })
    case .valueNotFound(_, let c): return ("valueNotFound", c.codingPath.map { $0.stringValue })
    case .keyNotFound(let k, let c): return ("keyNotFound:" + k.stringValue, c.codingPath.map { $0.stringValue })
    case .dataCorrupted(let c): return ("dataCorrupted", c.codingPath.map { $0.stringValue })
    @unknown default: return ("unknownDecodingError", [])
    }
}

private func decodeArray(_ r: Recorder, _ json: String, _ decoder: JSONDecoder = JSONDecoder()) {
    var bits: [UInt]? = nil
    var kind = "none"
    var path: [String] = []
    do {
        bits = try decoder.decode([CGFloat].self, from: Data(json.utf8)).map { $0.bitPattern }
    } catch {
        (kind, path) = kindOf(error)
    }
    r.record("bits", bits)
    r.record("values", bits?.map { String(Double(bitPattern: UInt64($0))) })
    r.record("error", kind)
    r.record("path", path)
}

func probe_Foundation_CGFloat_decode_top_level(_ r: Recorder) {
    do {
        let x = try JSONDecoder().decode(CGFloat.self, from: Data("2.25".utf8))
        r.record("bits", x.bitPattern)
        r.record("error", "none")
    } catch {
        r.record("error", kindOf(error).0)
    }
}
