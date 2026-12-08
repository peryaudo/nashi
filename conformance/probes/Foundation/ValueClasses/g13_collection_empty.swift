// SPDX-License-Identifier: Apache-2.0
// G13: the collection face of an empty NSData: indices, count, bytes, first, last.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_g13_collection_empty(_ r: Recorder) {
    let o: NSData = NSData()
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
