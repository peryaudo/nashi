// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether writing to the only value made without copying
// writes into the given memory.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_mutation_unique(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 4, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 4)
    do {
        var d = Data(bytesNoCopy: p, count: 4, deallocator: .none)
        d[0] = 9
        r.record("data", Array(d))
        r.record("memoryFirstByte", p.load(as: UInt8.self))
    }
    p.deallocate()
}
