// SPDX-License-Identifier: Apache-2.0
// D-2: as the public probe d2_top_level_decodable_ok, with P(a: 0, b: "").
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

private struct NSC_d2_top_level_decodable_ok_other_P: Codable {
    var a: Int
    var b: String
}

func probe_Foundation_NSCoding_d2_top_level_decodable_ok_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    try? archiver.encodeEncodable(NSC_d2_top_level_decodable_ok_other_P(a: 0, b: ""), forKey: "p")
    archiver.finishEncoding()
    guard let u = reader(archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var threw = false
    var caught: (any Error)? = nil
    var decoded: NSC_d2_top_level_decodable_ok_other_P? = nil
    do {
        decoded = try u.decodeTopLevelDecodable(NSC_d2_top_level_decodable_ok_other_P.self, forKey: "p")
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("a", decoded?.a)
    r.record("b", decoded?.b)
}
