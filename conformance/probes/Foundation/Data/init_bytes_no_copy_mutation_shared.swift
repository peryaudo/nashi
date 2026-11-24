// SPDX-License-Identifier: Apache-2.0
// Writing to a copy of a value made without copying leaves the first value and the memory alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_mutation_shared(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 4, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 4)
    do {
        let d = Data(bytesNoCopy: p, count: 4, deallocator: .none)
        var e = d
        e[0] = 9
        r.record("original", Array(d))
        r.record("copy", Array(e))
        r.record("memoryFirstByte", p.load(as: UInt8.self))
    }
    p.deallocate()
}
