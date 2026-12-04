// SPDX-License-Identifier: Apache-2.0
// B1: encodeBytes(_:length:forKey:) of [0, 1, 255], then decodeBytes(forKey:returnedLength:): the
// bytes and the length.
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

func probe_Foundation_NSCoding_b1_bytes_round_trip(_ r: Recorder) {
    let data = keyedArchive { a in
        let bytes: [UInt8] = [0, 1, 255]
        a.encodeBytes(bytes, length: bytes.count, forKey: "b")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var length = -1
    let p = u.decodeBytes(forKey: "b", returnedLength: &length)
    r.record("bytes", bytesOf(p, length))
    r.record("length", length)
}
