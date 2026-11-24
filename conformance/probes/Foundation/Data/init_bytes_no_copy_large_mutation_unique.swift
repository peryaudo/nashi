// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether writing to the only value made without copying
// writes into the given memory, for 1000 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_large_mutation_unique(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 1000, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 1000)
    do {
        var d = Data(bytesNoCopy: p, count: 1000, deallocator: .none)
        d[0] = 9
        r.record("dataByte", d[0])
        r.record("memoryByte", p.load(fromByteOffset: 0, as: UInt8.self))
    }
    p.deallocate()
}
