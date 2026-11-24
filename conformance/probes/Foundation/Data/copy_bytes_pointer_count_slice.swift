// SPDX-License-Identifier: Apache-2.0
// Interaction: copyBytes(to:count:) on a slice copies from the slice's first byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_pointer_count_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 2)
    p.initialize(repeating: 0, count: 2)
    d[3...].copyBytes(to: p, count: 2)
    r.record("memory", Array(UnsafeBufferPointer(start: p, count: 2)))
    p.deallocate()
}
