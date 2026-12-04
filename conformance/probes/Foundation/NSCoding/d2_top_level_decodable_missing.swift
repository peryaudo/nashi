// SPDX-License-Identifier: Apache-2.0
// D-2: decodeTopLevelDecodable(P.self, forKey:) of a missing key: whether it threw (domain and
// code) or returned nil.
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

private struct NSC_d2_top_level_decodable_missing_P: Codable {
    var a: Int
    var b: String
}

func probe_Foundation_NSCoding_d2_top_level_decodable_missing(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    try? archiver.encodeEncodable(NSC_d2_top_level_decodable_missing_P(a: 2, b: "y"), forKey: "p")
    archiver.finishEncoding()
    guard let u = reader(archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var threw = false
    var caught: (any Error)? = nil
    var decoded: NSC_d2_top_level_decodable_missing_P? = nil
    do {
        decoded = try u.decodeTopLevelDecodable(NSC_d2_top_level_decodable_missing_P.self, forKey: "absent")
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("a", decoded?.a)
    r.record("b", decoded?.b)
}
