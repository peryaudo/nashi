// SPDX-License-Identifier: Apache-2.0
// D-1: encodeEncodable of a Codable struct and decodeDecodable(_:forKey:) on an unarchiver from
// init(forReadingFrom:): the two fields.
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

private struct NSC_d1_codable_round_trip_P: Codable {
    var a: Int
    var b: String
}

private struct NSC_d1_codable_round_trip_Q: Codable {
    var a: Int
    var b: String
    var c: Int
}

func probe_Foundation_NSCoding_d1_codable_round_trip(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    var encodeThrew = false
    do {
        try archiver.encodeEncodable(NSC_d1_codable_round_trip_P(a: 1, b: "x"), forKey: "p")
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

    let value = u.decodeDecodable(NSC_d1_codable_round_trip_P.self, forKey: "p")
    r.record("a", value?.a)
    r.record("b", value?.b)
    r.record("error", errorInfo(u.error))
}
