// SPDX-License-Identifier: Apache-2.0
// Interaction, 4 bytes given without copying: whether a copy that outlives the first value
// delays the custom deallocator.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_custom_copy_keeps_alive(_ r: Recorder) {
    final class Log { var calls = 0 }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 4, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 3, count: 4)
    var kept = Data()
    do {
        let d = Data(bytesNoCopy: p, count: 4, deallocator: .custom({ pointer, _ in
            log.calls += 1
            pointer.deallocate()
        }))
        kept = d
    }
    r.record("callsWithCopyAlive", log.calls)
    r.record("bytes", Array(kept))
    kept = Data()
    r.record("callsAfter", log.calls)
}
