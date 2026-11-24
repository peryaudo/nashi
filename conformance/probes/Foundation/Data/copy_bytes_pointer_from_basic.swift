// SPDX-License-Identifier: Apache-2.0
// copyBytes(to:from:) with a pointer copies the bytes of the range.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_pointer_from_basic(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 4)
    p.initialize(repeating: 0xFF, count: 4)
    d.copyBytes(to: p, from: 1..<3)
    r.record("memory", Array(UnsafeBufferPointer(start: p, count: 4)))
    p.deallocate()
}
