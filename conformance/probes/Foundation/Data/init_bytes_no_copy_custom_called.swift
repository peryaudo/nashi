// SPDX-License-Identifier: Apache-2.0
// 8 bytes given without copying: how often the custom deallocator has been called while the
// value is in scope and after it is gone, and with which size.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_custom_called(_ r: Recorder) {
    final class Log { var sizes: [Int] = [] }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 8)
    do {
        let d = Data(bytesNoCopy: p, count: 8, deallocator: .custom({ pointer, size in
            log.sizes.append(size)
            pointer.deallocate()
        }))
        r.record("countWhileAlive", d.count)
        r.record("callsWhileAlive", log.sizes.count)
    }
    r.record("sizesAfter", log.sizes)
}
