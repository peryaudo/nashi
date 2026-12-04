// SPDX-License-Identifier: Apache-2.0
// B6: as the public probe b6_pointer_stable, with the bytes [4, 5] read twice with
// decodeBytes(forKey:returnedLength:): whether the two pointers are equal.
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

func probe_Foundation_NSCoding_b6_pointer_stable_other(_ r: Recorder) {
    let data = keyedArchive { a in
        let bytes: [UInt8] = [4, 5]
        a.encodeBytes(bytes, length: bytes.count, forKey: "b")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var l1 = 0
    var l2 = 0
    let p1 = u.decodeBytes(forKey: "b", returnedLength: &l1)
    let p2 = u.decodeBytes(forKey: "b", returnedLength: &l2)
    r.record("both_non_null", p1 != nil && p2 != nil)
    r.record("equal_pointers", p1 == p2)
}
