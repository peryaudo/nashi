// SPDX-License-Identifier: Apache-2.0
// G13: regions of an NSMutableData built by three appends: count and bytes of each.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_g13_regions_mutable_appends(_ r: Recorder) {
    let m = NSMutableData()
    for k in 0..<3 { m.append([UInt8(k + 1)] as [UInt8], length: 1) }
    let o: NSData = m
    r.record("regions_count", o.regions.count)
    r.record("regions", o.regions.map { ints($0) })
}
