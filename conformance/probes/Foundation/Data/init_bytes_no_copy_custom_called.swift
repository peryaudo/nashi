// SPDX-License-Identifier: Apache-2.0
// A custom deallocator is called once the buffer is gone, with the size it was given.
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
