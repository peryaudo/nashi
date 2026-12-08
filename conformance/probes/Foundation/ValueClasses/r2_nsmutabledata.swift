// SPDX-License-Identifier: Apache-2.0
// R2: an NSMutableData through a secure keyed archive: bytes, whether it is mutable, appended to.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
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

func probe_Foundation_ValueClasses_r2_nsmutabledata(_ r: Recorder) {
    let back = roundTrip(nsm([1, 2, 3]), NSMutableData.self)
    r.record("non_nil", back != nil)
    r.record("bytes", back.map { bytes($0) })
    let o: AnyObject? = back
    r.record("is_mutable", o is NSMutableData)
    if let m = o as? NSMutableData {
        m.append([4] as [UInt8], length: 1)
        r.record("after_append", bytes(m))
    }
}
