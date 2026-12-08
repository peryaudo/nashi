// SPDX-License-Identifier: Apache-2.0
// G13: the collection face of an NSMutableData of 3 bytes: indices, count, bytes, first, last.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g13_collection_5_other(_ r: Recorder) {
    let o: NSData = nsm([9, 0, 200])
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
