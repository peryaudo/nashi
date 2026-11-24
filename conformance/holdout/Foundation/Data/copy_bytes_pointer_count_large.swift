// SPDX-License-Identifier: Apache-2.0
// copyBytes(to:count:) of 150 bytes of a 200-byte buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_pointer_count_large(_ r: Recorder) {
    let d = Data((0..<200).map { UInt8($0) })
    let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 150)
    p.initialize(repeating: 0, count: 150)
    d.copyBytes(to: p, count: 150)
    let copy = Array(UnsafeBufferPointer(start: p, count: 150))
    r.record("first", copy[0])
    r.record("last", copy[149])
    r.record("inOrder", copy.enumerated().allSatisfy { Int($0.element) == $0.offset })
    p.deallocate()
}
