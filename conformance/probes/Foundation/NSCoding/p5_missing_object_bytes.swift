// SPDX-License-Identifier: Apache-2.0
// P5: decodeObject(forKey:) and decodeBytes(forKey:returnedLength:) of a missing key; the length
// variable is 99 before the call.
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

func probe_Foundation_NSCoding_p5_missing_object_bytes(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int(1), forKey: "x")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let object = u.decodeObject(forKey: "absent")
    r.record("object_is_nil", object == nil)
    var length = 99
    let bytes = u.decodeBytes(forKey: "absent", returnedLength: &length)
    r.record("bytes_is_nil", bytes == nil)
    r.record("length_after", length)
}
