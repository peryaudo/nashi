// SPDX-License-Identifier: Apache-2.0
// P1: Int 0, 1, -1, Int.max and Int.min round-tripped and read with decodeInteger(forKey:); the
// extremes as text.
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

func probe_Foundation_NSCoding_p1_int(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int(0), forKey: "zero")
        a.encode(Int(1), forKey: "one")
        a.encode(Int(-1), forKey: "minus_one")
        a.encode(Int.max, forKey: "max")
        a.encode(Int.min, forKey: "min")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("zero", u.decodeInteger(forKey: "zero"))
    r.record("one", u.decodeInteger(forKey: "one"))
    r.record("minus_one", u.decodeInteger(forKey: "minus_one"))
    r.record("max", "\(u.decodeInteger(forKey: "max"))")
    r.record("min", "\(u.decodeInteger(forKey: "min"))")
}
