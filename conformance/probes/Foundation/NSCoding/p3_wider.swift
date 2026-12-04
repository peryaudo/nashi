// SPDX-License-Identifier: Apache-2.0
// P3: Int32(-5) read with decodeInt64 and decodeInteger, encodeCInt(-7) with decodeInt64, and
// Int.max with decodeInt64 (as text).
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

func probe_Foundation_NSCoding_p3_wider(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int32(-5), forKey: "i32")
        a.encodeCInt(-7, forKey: "c")
        a.encode(Int.max, forKey: "max")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("i32_int64", u.decodeInt64(forKey: "i32"))
    r.record("i32_integer", u.decodeInteger(forKey: "i32"))
    r.record("c_int64", u.decodeInt64(forKey: "c"))
    r.record("max_int64", "\(u.decodeInt64(forKey: "max"))")
}
