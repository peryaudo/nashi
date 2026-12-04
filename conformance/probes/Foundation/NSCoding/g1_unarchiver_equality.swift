// SPDX-License-Identifier: Apache-2.0
// G1: two NSKeyedUnarchivers of one archive (both alive): == false; an instance == itself;
// hashValue read twice equal.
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

func probe_Foundation_NSCoding_g1_unarchiver_equality(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(Int(1), forKey: "x") }
    guard let a = reader(data), let b = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("a_equals_b", a == b)
    r.record("a_equals_a", a == a)
    r.record("hash_stable", a.hashValue == a.hashValue)
}
