// SPDX-License-Identifier: Apache-2.0
// D-2: decodeTopLevelDecodable(Q.self, forKey:) where Q has a field c that P does not encode:
// whether it threw, and the DecodingError case.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

private struct NSC_d2_top_level_mismatch_P: Codable {
    var a: Int
    var b: String
}

private struct NSC_d2_top_level_mismatch_Q: Codable {
    var a: Int
    var b: String
    var c: Int
}

private func decodingCase(_ error: (any Error)?) -> Any {
    guard let error = error else { return Optional<Int>.none as Any }
    if let decoding = error as? DecodingError {
        switch decoding {
        case .keyNotFound: return "keyNotFound"
        case .typeMismatch: return "typeMismatch"
        case .valueNotFound: return "valueNotFound"
        case .dataCorrupted: return "dataCorrupted"
        @unknown default: return "other DecodingError"
        }
    }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_d2_top_level_mismatch(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    var encodeThrew = false
    do {
        try archiver.encodeEncodable(NSC_d2_top_level_mismatch_P(a: 1, b: "x"), forKey: "p")
    } catch {
        encodeThrew = true
    }
    archiver.finishEncoding()
    let data = archiver.encodedData
    r.record("encode_threw", encodeThrew)
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)

    var threw = false
    var caught: (any Error)? = nil
    var value: NSC_d2_top_level_mismatch_Q? = nil
    do {
        value = try u.decodeTopLevelDecodable(NSC_d2_top_level_mismatch_Q.self, forKey: "p")
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("case", decodingCase(caught))
    r.record("value_is_nil", value == nil)
}
