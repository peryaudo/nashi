// SPDX-License-Identifier: Apache-2.0
// P3: as the public probe p3_int64_narrower, with Int64(-9).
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

func probe_Foundation_NSCoding_p3_int64_narrower_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int64(-9), forKey: "w")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("integer", u.decodeInteger(forKey: "w"))
    r.record("int32", u.decodeInt32(forKey: "w"))
    r.record("cint", u.decodeCInt(forKey: "w"))
    r.record("int64", u.decodeInt64(forKey: "w"))
}
