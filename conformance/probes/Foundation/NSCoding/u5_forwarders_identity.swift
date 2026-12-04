// SPDX-License-Identifier: Apache-2.0
// U5: one NSMutableString through encodeRootObject, encodeBycopyObject and encodeByrefObject on a
// keyed archiver, then decodeObject() three times on an unarchiver from init(forReadingWith:)
// (secure coding off) under setErrorAndReturn: the strings, whether the three are ===, and error.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_u5_forwarders_identity(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let shared = NSMutableString(string: "one")
    archiver.encodeRootObject(shared)
    archiver.encodeBycopyObject(shared)
    archiver.encodeByrefObject(shared)
    archiver.finishEncoding()
    let u = NSKeyedUnarchiver(forReadingWith: archiver.encodedData)
    u.decodingFailurePolicy = .setErrorAndReturn
    r.record("requires_secure_coding", u.requiresSecureCoding)
    let objects = (0..<3).map { _ in u.decodeObject() as AnyObject? }
    r.record("strings", objects.map { ($0 as? NSString).map { $0 as String } })
    r.record("identical", objects[0] != nil && objects[0] === objects[1] && objects[1] === objects[2])
    r.record("error", errorInfo(u.error))
}
