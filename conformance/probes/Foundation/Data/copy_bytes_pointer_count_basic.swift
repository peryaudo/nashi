// SPDX-License-Identifier: Apache-2.0
// copyBytes(to:count:) copies the first bytes and no more.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_pointer_count_basic(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 4)
    p.initialize(repeating: 0xFF, count: 4)
    d.copyBytes(to: p, count: 2)
    r.record("memory", Array(UnsafeBufferPointer(start: p, count: 4)))
    p.deallocate()
}
