// SPDX-License-Identifier: Apache-2.0
// D-2: decodeDecodable(Q.self, forKey:) of the same key: nil or not, and error.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private struct NSC_d2_decodable_mismatch_P: Codable {
    var a: Int
    var b: String
}

private struct NSC_d2_decodable_mismatch_Q: Codable {
    var a: Int
    var b: String
    var c: Int
}

func probe_Foundation_NSCoding_d2_decodable_mismatch(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    var encodeThrew = false
    do {
        try archiver.encodeEncodable(NSC_d2_decodable_mismatch_P(a: 1, b: "x"), forKey: "p")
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

    let value = u.decodeDecodable(NSC_d2_decodable_mismatch_Q.self, forKey: "p")
    r.record("value_is_nil", value == nil)
    r.record("error", errorInfo(u.error))
}
