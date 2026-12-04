// SPDX-License-Identifier: Apache-2.0
// B5: as the public probe b5_nil_length_pointer, with the one byte [200]:
// decodeBytes(forKey:returnedLength: nil), whether the pointer is non-null, and its first
// byte.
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

func probe_Foundation_NSCoding_b5_nil_length_pointer_other(_ r: Recorder) {
    let data = keyedArchive { a in
        let bytes: [UInt8] = [200]
        a.encodeBytes(bytes, length: bytes.count, forKey: "b")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let p = u.decodeBytes(forKey: "b", returnedLength: nil)
    r.record("non_null", p != nil)
    r.record("first_byte", p.map { Int($0[0]) })
}
