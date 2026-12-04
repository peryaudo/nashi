// SPDX-License-Identifier: Apache-2.0
// P9: an Int 5 and then a Bool true under one key: decodeBool and decodeInteger of it.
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

func probe_Foundation_NSCoding_p9_int_then_bool(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int(5), forKey: "k")
        a.encode(true, forKey: "k")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("bool", u.decodeBool(forKey: "k"))
    r.record("integer", u.decodeInteger(forKey: "k"))
}
