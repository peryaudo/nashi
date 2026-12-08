// SPDX-License-Identifier: Apache-2.0
// G13: the collection face of an NSMutableData built by three appends: indices, count, bytes, first, last.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_g13_collection_mutable_appends(_ r: Recorder) {
    let m = NSMutableData()
    for k in 0..<3 { m.append([UInt8(k + 1)] as [UInt8], length: 1) }
    let o: NSData = m
    r.record("start_index", o.startIndex)
    r.record("end_index", o.endIndex)
    r.record("count", o.count)
    r.record("array", Array(o).map { Int($0) })
    var loop: [Int] = []
    for b in o { loop.append(Int(b)) }
    r.record("for_bytes", loop)
    r.record("first", o.first.map { Int($0) })
    r.record("last", o.last.map { Int($0) })
}
