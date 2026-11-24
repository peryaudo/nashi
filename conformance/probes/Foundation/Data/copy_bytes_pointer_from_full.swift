// SPDX-License-Identifier: Apache-2.0
// Boundary: the whole range.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_pointer_from_full(_ r: Recorder) {
    let d = Data([7, 8, 9])
    let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 3)
    p.initialize(repeating: 0, count: 3)
    d.copyBytes(to: p, from: 0..<3)
    r.record("memory", Array(UnsafeBufferPointer(start: p, count: 3)))
    p.deallocate()
}
