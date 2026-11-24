// SPDX-License-Identifier: Apache-2.0
// 1000 bytes given without copying: how often the custom deallocator has been called while the
// value is alive and after it is gone, and with which size.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_large_custom_called(_ r: Recorder) {
    final class Log { var sizes: [Int] = [] }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 1000, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 1000)
    do {
        let d = Data(bytesNoCopy: p, count: 1000, deallocator: .custom({ _, size in log.sizes.append(size) }))
        let callsWhileAlive = withExtendedLifetime(d) { log.sizes.count }
        r.record("callsWhileAlive", callsWhileAlive)
    }
    r.record("sizesAfter", log.sizes)
    p.deallocate()
}
