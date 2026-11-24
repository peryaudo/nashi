// SPDX-License-Identifier: Apache-2.0
// 1000 bytes given without copying: whether withUnsafeBytes hands back the given address.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_large_same_address(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 1000, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 2, count: 1000)
    do {
        let d = Data(bytesNoCopy: p, count: 1000, deallocator: .none)
        let given = UnsafeRawPointer(p)
        let sameAddress: Bool = d.withUnsafeBytes { (b: UnsafeRawBufferPointer) in b.baseAddress == given }
        r.record("sameAddress", sameAddress)
    }
    p.deallocate()
}
