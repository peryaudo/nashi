// SPDX-License-Identifier: Apache-2.0
// The custom deallocator receives the pointer the buffer was made with.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_custom_pointer(_ r: Recorder) {
    final class Log { var same: [Bool] = [] }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 2, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 0, count: 2)
    let address = Int(bitPattern: p)
    do {
        let d = Data(bytesNoCopy: p, count: 2, deallocator: .custom({ pointer, _ in
            log.same.append(Int(bitPattern: pointer) == address)
            pointer.deallocate()
        }))
        _ = d.count
    }
    r.record("samePointer", log.same)
}
