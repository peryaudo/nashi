// SPDX-License-Identifier: Apache-2.0
// getIndexes(_:) copies all.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_get_indexes_all(_ r: Recorder) {
    let p = NSIndexPath(indexes: [1, 2, 3], length: 3)
    var buf = [Int](repeating: -9, count: 4)
    buf.withUnsafeMutableBufferPointer { p.getIndexes($0.baseAddress!) }
    r.record("three", buf)
    var buf2 = [Int](repeating: -9, count: 2)
    buf2.withUnsafeMutableBufferPointer { NSIndexPath().getIndexes($0.baseAddress!) }
    r.record("empty", buf2)
}
