// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the decoder's non-conforming float strategy reaches CGFloat.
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

func probe_Foundation_CGFloat_decode_nonconforming_strings(_ r: Recorder) {
    let d = JSONDecoder()
    d.nonConformingFloatDecodingStrategy = .convertFromString(positiveInfinity: "inf", negativeInfinity: "-inf", nan: "nan")
    decodeArray(r, "[\"inf\", \"-inf\", 1]", d)
}
