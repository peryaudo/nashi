// SPDX-License-Identifier: Apache-2.0
// Whether writing to the only value made without copying writes into the given memory, for
// 4096 bytes and the last byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_4096_mutation_unique(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 4096, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 4096)
    do {
        var d = Data(bytesNoCopy: p, count: 4096, deallocator: .none)
        d[4095] = 7
        r.record("dataByte", d[4095])
        r.record("memoryByte", p.load(fromByteOffset: 4095, as: UInt8.self))
    }
    p.deallocate()
}
