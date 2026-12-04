// SPDX-License-Identifier: Apache-2.0
// S5: as the public probe s5_unchecked_decode_secure, with the NSString "word" under the key
// "t": decodeObject(forKey:) on an unarchiver from init(forReadingFrom:), the string, or nil
// and error.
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

func probe_Foundation_NSCoding_s5_unchecked_decode_secure_other(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(NSString(string: "word"), forKey: "t") }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let value = u.decodeObject(forKey: "t")
    r.record("value", (value as? NSString).map { $0 as String })
    r.record("error", errorInfo(u.error))
}
