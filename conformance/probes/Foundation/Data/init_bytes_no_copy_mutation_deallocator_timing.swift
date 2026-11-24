// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether writing to the only value made without copying
// already runs its custom deallocator.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_mutation_deallocator_timing(_ r: Recorder) {
    final class Log { var calls = 0 }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 4, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 4)
    do {
        var d = Data(bytesNoCopy: p, count: 4, deallocator: .custom({ _, _ in log.calls += 1 }))
        d[1] = 5
        r.record("callsAfterWrite", log.calls)
        r.record("data", Array(d))
    }
    r.record("callsAfterScope", log.calls)
    p.deallocate()
}
