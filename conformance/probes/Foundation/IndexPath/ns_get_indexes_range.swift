// SPDX-License-Identifier: Apache-2.0
// getIndexes(_:range:) writes only the range.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_get_indexes_range(_ r: Recorder) {
    let p = NSIndexPath(indexes: [1, 2, 3], length: 3)
    var results: [[Int]] = []
    for (loc, len) in [(0, 0), (0, 3), (1, 1), (3, 0)] {
        var buf = [Int](repeating: -9, count: 3)
        buf.withUnsafeMutableBufferPointer { p.getIndexes($0.baseAddress!, range: NSRange(location: loc, length: len)) }
        results.append(buf)
    }
    r.record("buffers", results)
}
