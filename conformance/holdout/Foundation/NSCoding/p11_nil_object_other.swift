// SPDX-License-Identifier: Apache-2.0
// P11: as the public probe p11_nil_object, with the key "empty" beside an Int under "x":
// containsValue(forKey:) of the key encoded with encode(nil as Any?, forKey:), and
// decodeObject(forKey:) of it.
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

func probe_Foundation_NSCoding_p11_nil_object_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int(1), forKey: "x")
        a.encode(nil as Any?, forKey: "empty")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("contains", u.containsValue(forKey: "empty"))
    let object = u.decodeObject(forKey: "empty")
    r.record("object_is_nil", object == nil)
    r.record("error", errorInfo(u.error))
}
