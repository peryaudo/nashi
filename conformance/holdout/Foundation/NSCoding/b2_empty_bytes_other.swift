// SPDX-License-Identifier: Apache-2.0
// B2: as the public probe b2_empty_bytes, with the keys "n" and "w" and a three-byte array
// behind the zero-length pointer: containsValue for both, and what
// decodeBytes(forKey:returnedLength:) returns for each.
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

func probe_Foundation_NSCoding_b2_empty_bytes_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encodeBytes(nil, length: 0, forKey: "n")
        let one: [UInt8] = [1, 2, 3]
        a.encodeBytes(one, length: 0, forKey: "w")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("contains_e", u.containsValue(forKey: "n"))
    r.record("contains_z", u.containsValue(forKey: "w"))
    var lengthE = 99
    let e = u.decodeBytes(forKey: "n", returnedLength: &lengthE)
    r.record("e_is_nil", e == nil)
    r.record("e_length", lengthE)
    var lengthZ = 99
    let z = u.decodeBytes(forKey: "w", returnedLength: &lengthZ)
    r.record("z_is_nil", z == nil)
    r.record("z_length", lengthZ)
}
