// SPDX-License-Identifier: Apache-2.0
// R2: an NSData of 3 bytes through a secure keyed archive: the bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a data object as integers, read with getBytes(_:length:) into a buffer of the probe.
private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

/// Archives an object with secure coding and unarchives it as the given class.
private func roundTrip<T: NSObject & NSSecureCoding>(_ o: T, _ type: T.Type) -> T? {
    guard let a = try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClass: type, from: a)
}

func probe_Foundation_ValueClasses_r2_nsdata_3_other(_ r: Recorder) {
    let back = roundTrip(nsd([255, 0, 128]), NSData.self)
    r.record("non_nil", back != nil)
    r.record("bytes", back.map { bytes($0) })
}
