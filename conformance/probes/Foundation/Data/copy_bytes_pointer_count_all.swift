// SPDX-License-Identifier: Apache-2.0
// Boundary: a count equal to the data's count.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_pointer_count_all(_ r: Recorder) {
    let d = Data([1, 2, 3])
    let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 3)
    p.initialize(repeating: 0, count: 3)
    d.copyBytes(to: p, count: d.count)
    r.record("memory", Array(UnsafeBufferPointer(start: p, count: 3)))
    p.deallocate()
}
