// SPDX-License-Identifier: Apache-2.0
// B3: decodeBytes(forKey:minimumLength:) with minimum 3 of three bytes: the bytes, and error.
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

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_b3_minimum_length_enough(_ r: Recorder) {
    let data = keyedArchive { a in
        let bytes: [UInt8] = [0, 1, 255]
        a.encodeBytes(bytes, length: bytes.count, forKey: "b")
        a.encode(Int(5), forKey: "five")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let p = u.decodeBytes(forKey: "b", minimumLength: 3)
    r.record("bytes", bytesOf(p, 3))
    r.record("error", errorInfo(u.error))
}
