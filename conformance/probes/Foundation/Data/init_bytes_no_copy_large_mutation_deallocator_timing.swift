// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether writing to the only value made without copying
// already runs its custom deallocator, for 1000 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_large_mutation_deallocator_timing(_ r: Recorder) {
    final class Log { var calls = 0 }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 1000, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 1000)
    do {
        var d = Data(bytesNoCopy: p, count: 1000, deallocator: .custom({ _, _ in log.calls += 1 }))
        d[1] = 5
        let callsAfterWrite = withExtendedLifetime(d) { log.calls }
        r.record("callsAfterWrite", callsAfterWrite)
    }
    r.record("callsAfterScope", log.calls)
    p.deallocate()
}
