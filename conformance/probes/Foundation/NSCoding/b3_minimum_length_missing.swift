// SPDX-License-Identifier: Apache-2.0
// B3: decodeBytes(forKey:minimumLength:) with minimum 0 of a missing key: nil or not, and error
// (whether a missing key is a failure).
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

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

func probe_Foundation_NSCoding_b3_minimum_length_missing(_ r: Recorder) {
    let data = keyedArchive { a in
        let bytes: [UInt8] = [0, 1, 255]
        a.encodeBytes(bytes, length: bytes.count, forKey: "b")
        a.encode(Int(5), forKey: "five")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let p = u.decodeBytes(forKey: "absent", minimumLength: 0)
    r.record("is_nil", p == nil)
    r.record("error", errorInfo(u.error))
}
