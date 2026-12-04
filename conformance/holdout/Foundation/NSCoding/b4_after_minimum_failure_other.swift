// SPDX-License-Identifier: Apache-2.0
// B4: as the public probe b4_after_minimum_failure, after decodeBytes(forKey:minimumLength: 3)
// of the two bytes [9, 8] failed: decodeInteger of a key holding 6 and
// decodeBytes(forKey:returnedLength:) of the bytes.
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

/// Bytes returned through a pointer, copied at once; nil for a null pointer.
private func bytesOf(_ pointer: UnsafeRawPointer?, _ count: Int) -> [Int]? {
    guard let pointer = pointer else { return nil }
    return UnsafeRawBufferPointer(start: pointer, count: max(count, 0)).map { Int($0) }
}

func probe_Foundation_NSCoding_b4_after_minimum_failure_other(_ r: Recorder) {
    let data = keyedArchive { a in
        let bytes: [UInt8] = [9, 8]
        a.encodeBytes(bytes, length: bytes.count, forKey: "b")
        a.encode(Int(6), forKey: "five")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let failed = u.decodeBytes(forKey: "b", minimumLength: 3)
    r.record("failed_is_nil", failed == nil)
    r.record("five", u.decodeInteger(forKey: "five"))
    var length = -1
    let p = u.decodeBytes(forKey: "b", returnedLength: &length)
    r.record("bytes", bytesOf(p, length))
}
