// SPDX-License-Identifier: Apache-2.0
// The iterator of a 100-byte buffer gives every byte in order.
import Foundation
import ProbeKit

func probe_Foundation_Data_iterator_large(_ r: Recorder) {
    let d = Data((0..<100).map { UInt8($0) })
    var it = d.makeIterator()
    var seen: [UInt8] = []
    while let b = it.next() { seen.append(b) }
    r.record("count", seen.count)
    r.record("inOrder", seen.enumerated().allSatisfy { Int($0.element) == $0.offset })
}
