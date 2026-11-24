// SPDX-License-Identifier: Apache-2.0
// copyBytes(to:from:) with a pointer for the last bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_pointer_from_tail(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 3)
    p.initialize(repeating: 0xFF, count: 3)
    d.copyBytes(to: p, from: 3..<5)
    r.record("memory", Array(UnsafeBufferPointer(start: p, count: 3)))
    p.deallocate()
}
