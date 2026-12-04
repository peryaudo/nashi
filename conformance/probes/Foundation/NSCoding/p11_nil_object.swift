// SPDX-License-Identifier: Apache-2.0
// P11: containsValue(forKey:) of a key encoded with encode(nil as Any?, forKey:), and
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

func probe_Foundation_NSCoding_p11_nil_object(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(nil as Any?, forKey: "none")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("contains", u.containsValue(forKey: "none"))
    let object = u.decodeObject(forKey: "none")
    r.record("object_is_nil", object == nil)
    r.record("error", errorInfo(u.error))
}
