// SPDX-License-Identifier: Apache-2.0
// U4: encodeBytes(_:length:) of [7, 8, 9] and decodeBytes(withReturnedLength:): the bytes and the
// length. May end the process.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

/// Bytes returned through a pointer, copied at once; nil for a null pointer.
private func bytesOf(_ pointer: UnsafeRawPointer?, _ count: Int) -> [Int]? {
    guard let pointer = pointer else { return nil }
    return UnsafeRawBufferPointer(start: pointer, count: max(count, 0)).map { Int($0) }
}

func probe_Foundation_NSCoding_u4_bytes_round_trip(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let bytes: [UInt8] = [7, 8, 9]
    archiver.encodeBytes(bytes, length: bytes.count)
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var length = -1
    let p = u.decodeBytes(withReturnedLength: &length)
    r.record("bytes", bytesOf(p, length))
    r.record("length", length)
}
