// SPDX-License-Identifier: Apache-2.0
// Appending to the only value made without copying: the deallocator calls and the given memory.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_append_deallocator_timing(_ r: Recorder) {
    final class Log { var calls = 0 }
    let log = Log()
    let p = UnsafeMutableRawPointer.allocate(byteCount: 2, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 6, count: 2)
    do {
        var d = Data(bytesNoCopy: p, count: 2, deallocator: .custom({ _, _ in log.calls += 1 }))
        d.append(Data([1, 2, 3]))
        r.record("callsAfterAppend", log.calls)
        r.record("data", Array(d))
        r.record("memoryFirstByte", p.load(as: UInt8.self))
    }
    r.record("callsAfterScope", log.calls)
    p.deallocate()
}
