// SPDX-License-Identifier: Apache-2.0
// Interaction: a buffer made without copying equals one made by copying the same bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_equal_no_copy_and_copied(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 3, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 4, count: 3)
    do {
        let d = Data(bytesNoCopy: p, count: 3, deallocator: .none)
        r.record("equal", d == Data([4, 4, 4]))
    }
    p.deallocate()
}
