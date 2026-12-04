// SPDX-License-Identifier: Apache-2.0
// P3: encodeCInt(Int32.min, forKey:) read with decodeInt32, decodeInteger and decodeInt64.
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

func probe_Foundation_NSCoding_p3_cint_as_wider(_ r: Recorder) {
    let data = keyedArchive { a in a.encodeCInt(Int32.min, forKey: "c") }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("int32", u.decodeInt32(forKey: "c"))
    r.record("integer", u.decodeInteger(forKey: "c"))
    r.record("int64", u.decodeInt64(forKey: "c"))
}
