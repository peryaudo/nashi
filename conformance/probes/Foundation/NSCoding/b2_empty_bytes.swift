// SPDX-License-Identifier: Apache-2.0
// B2: encodeBytes(nil, length: 0) and encodeBytes(p, length: 0) of a one-byte array: containsValue
// and decodeBytes(forKey:returnedLength:) of each.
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

func probe_Foundation_NSCoding_b2_empty_bytes(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encodeBytes(nil, length: 0, forKey: "e")
        let one: [UInt8] = [42]
        a.encodeBytes(one, length: 0, forKey: "z")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("contains_e", u.containsValue(forKey: "e"))
    r.record("contains_z", u.containsValue(forKey: "z"))
    var lengthE = 99
    let e = u.decodeBytes(forKey: "e", returnedLength: &lengthE)
    r.record("e_is_nil", e == nil)
    r.record("e_length", lengthE)
    var lengthZ = 99
    let z = u.decodeBytes(forKey: "z", returnedLength: &lengthZ)
    r.record("z_is_nil", z == nil)
    r.record("z_length", lengthZ)
}
