// SPDX-License-Identifier: Apache-2.0
// 300 bytes given without copying: whether a copy that outlives the first value delays the
// custom deallocator.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_300_custom_copy_keeps_alive(_ r: Recorder) {
    final class Log { var calls = 0 }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 300, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 4, count: 300)
    var kept = Data()
    do {
        let d = Data(bytesNoCopy: p, count: 300, deallocator: .custom({ _, _ in log.calls += 1 }))
        kept = d
    }
    let callsWithCopyAlive = withExtendedLifetime(kept) { log.calls }
    r.record("callsWithCopyAlive", callsWithCopyAlive)
    r.record("copyCount", kept.count)
    kept = Data()
    r.record("callsAfter", log.calls)
    p.deallocate()
}
