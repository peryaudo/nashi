// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a custom deallocator runs for a count of 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_zero_count(_ r: Recorder) {
    final class Log { var sizes: [Int] = [] }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    do {
        let d = Data(bytesNoCopy: p, count: 0, deallocator: .custom({ _, size in log.sizes.append(size) }))
        r.record("count", d.count)
    }
    r.record("sizesAfter", log.sizes)
    p.deallocate()
}
