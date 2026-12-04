// SPDX-License-Identifier: Apache-2.0
// P6: as the public probe p6_integer_as_bool, with an Int 7: decodeBool(forKey:) of it, and
// error afterwards. May end the process.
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

func probe_Foundation_NSCoding_p6_integer_as_bool_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int(7), forKey: "j")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let value = u.decodeBool(forKey: "j")
    r.record("value", value)
    r.record("error", errorInfo(u.error))
}
