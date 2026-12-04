// SPDX-License-Identifier: Apache-2.0
// P1: as the public probe p1_int32, with the Int32 values 7 and -70000.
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

func probe_Foundation_NSCoding_p1_int32_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int32(7), forKey: "seven")
        a.encode(Int32(-70000), forKey: "neg")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("seven", u.decodeInt32(forKey: "seven"))
    r.record("neg", u.decodeInt32(forKey: "neg"))
}
