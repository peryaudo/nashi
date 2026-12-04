// SPDX-License-Identifier: Apache-2.0
// U5: encodeRootObject, encodeBycopyObject, encodeByrefObject and encodeConditionalObject (the
// last also encoded before), then decodeObject() five times on an unarchiver from
// init(forReadingWith:) (secure coding off) under setErrorAndReturn: the strings and error.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_u5_object_encoders(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let a = NSString(string: "root")
    let b = NSString(string: "bycopy")
    let c = NSString(string: "byref")
    let d = NSMutableString(string: "conditional")
    archiver.encode(d as Any?)
    archiver.encodeRootObject(a)
    archiver.encodeBycopyObject(b)
    archiver.encodeByrefObject(c)
    archiver.encodeConditionalObject(d)
    archiver.finishEncoding()
    let u = NSKeyedUnarchiver(forReadingWith: archiver.encodedData)
    u.decodingFailurePolicy = .setErrorAndReturn
    r.record("requires_secure_coding", u.requiresSecureCoding)
    var out: [String?] = []
    for _ in 0..<5 { out.append((u.decodeObject() as? NSString).map { $0 as String }) }
    r.record("decoded", out)
    r.record("error", errorInfo(u.error))
}
