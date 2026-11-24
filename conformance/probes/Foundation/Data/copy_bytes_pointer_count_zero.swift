// SPDX-License-Identifier: Apache-2.0
// Boundary: a count of 0 copies nothing.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_pointer_count_zero(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 2)
    p.initialize(repeating: 0xFF, count: 2)
    d.copyBytes(to: p, count: 0)
    r.record("memory", Array(UnsafeBufferPointer(start: p, count: 2)))
    p.deallocate()
}
