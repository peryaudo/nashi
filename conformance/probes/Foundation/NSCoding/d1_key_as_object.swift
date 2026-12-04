// SPDX-License-Identifier: Apache-2.0
// D-1: decodeObject(forKey:) of the key encodeEncodable wrote: nil, or the kind of object it
// holds, and error.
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

private struct NSC_d1_key_as_object_P: Codable {
    var a: Int
    var b: String
}

private struct NSC_d1_key_as_object_Q: Codable {
    var a: Int
    var b: String
    var c: Int
}

func probe_Foundation_NSCoding_d1_key_as_object(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    var encodeThrew = false
    do {
        try archiver.encodeEncodable(NSC_d1_key_as_object_P(a: 1, b: "x"), forKey: "p")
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

    let object = u.decodeObject(forKey: "p")
    let kind: String
    if object == nil { kind = "nil" }
    else if object is NSData { kind = "NSData" }
    else if object is NSDictionary { kind = "NSDictionary" }
    else if object is NSString { kind = "NSString" }
    else { kind = "other" }
    r.record("kind", kind)
    r.record("error", errorInfo(u.error))
}
