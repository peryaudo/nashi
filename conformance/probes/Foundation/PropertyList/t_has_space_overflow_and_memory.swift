// SPDX-License-Identifier: Apache-2.0
// N14: hasSpaceAvailable after a write larger than the room left on a buffer, and the open, write and close states of a memory output.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_has_space_overflow_and_memory(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0, count: 4)
    buffer.withUnsafeMutableBufferPointer { p in
        let s = OutputStream(toBuffer: p.baseAddress!, capacity: 4)
        s.open()
        let two: [UInt8] = [1, 2]
        let three: [UInt8] = [7, 8, 9]
        _ = s.write(two, maxLength: 2)
        r.record("overflow_count", s.write(three, maxLength: 3))
        r.record("overflow_status", s.streamStatus.rawValue)
        r.record("overflow_space", s.hasSpaceAvailable)
        r.record("overflow_error_set", s.streamError != nil)
        s.close()
    }
    let m = OutputStream(toMemory: ())
    r.record("mem_before_open", m.hasSpaceAvailable)
    m.open()
    r.record("mem_after_open", m.hasSpaceAvailable)
    let one: [UInt8] = [1]
    _ = m.write(one, maxLength: 1)
    r.record("mem_after_write", m.hasSpaceAvailable)
    m.close()
    r.record("mem_after_close", m.hasSpaceAvailable)
}
