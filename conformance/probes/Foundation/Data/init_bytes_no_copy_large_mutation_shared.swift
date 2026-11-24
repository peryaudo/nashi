// SPDX-License-Identifier: Apache-2.0
// 1000 bytes given without copying: whether a write to a copy reaches the given memory, and
// whether it runs the custom deallocator while the first value is alive.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_large_mutation_shared(_ r: Recorder) {
    final class Log { var calls = 0 }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 1000, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 1000)
    do {
        let d = Data(bytesNoCopy: p, count: 1000, deallocator: .custom({ _, _ in log.calls += 1 }))
        var e = d
        e[0] = 9
        let callsAfterWrite = withExtendedLifetime(d) { log.calls }
        r.record("callsAfterWrite", callsAfterWrite)
        r.record("originalByte", d[0])
        r.record("copyByte", e[0])
        r.record("memoryByte", p.load(as: UInt8.self))
    }
    p.deallocate()
}
