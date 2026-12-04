// SPDX-License-Identifier: Apache-2.0
// D-4: as the public probe d4_missing, with decodeDecodable([Int].self, forKey: "nope") of an
// archive holding only an Int.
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

func probe_Foundation_NSCoding_d4_missing_other(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(Int(1), forKey: "x") }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let value = u.decodeDecodable([Int].self, forKey: "nope")
    r.record("value_is_nil", value == nil)
    r.record("error", errorInfo(u.error))
}
