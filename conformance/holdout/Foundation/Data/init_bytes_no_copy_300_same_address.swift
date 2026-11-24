// SPDX-License-Identifier: Apache-2.0
// 300 bytes given without copying: whether withUnsafeBytes hands back the given address.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_300_same_address(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 300, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 5, count: 300)
    do {
        let d = Data(bytesNoCopy: p, count: 300, deallocator: .none)
        let given = UnsafeRawPointer(p)
        let sameAddress: Bool = d.withUnsafeBytes { (b: UnsafeRawBufferPointer) in b.baseAddress == given }
        r.record("sameAddress", sameAddress)
    }
    p.deallocate()
}
