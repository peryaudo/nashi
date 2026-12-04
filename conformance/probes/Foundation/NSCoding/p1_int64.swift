// SPDX-License-Identifier: Apache-2.0
// P1: Int64.max and Int64.min round-tripped and read with decodeInt64(forKey:), as text.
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

func probe_Foundation_NSCoding_p1_int64(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int64.max, forKey: "max")
        a.encode(Int64.min, forKey: "min")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("max", "\(u.decodeInt64(forKey: "max"))")
    r.record("min", "\(u.decodeInt64(forKey: "min"))")
}
