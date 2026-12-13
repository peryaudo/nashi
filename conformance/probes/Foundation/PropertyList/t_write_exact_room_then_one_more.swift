// SPDX-License-Identifier: Apache-2.0
// T2: a write of exactly the room left, then one more byte: both counts, the status and the buffer.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_write_exact_room_then_one_more(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0xAA, count: 4)
    let a: [UInt8] = [1, 2, 3, 4]
    let b: [UInt8] = [9]
    buffer.withUnsafeMutableBufferPointer { p in
        let s = OutputStream(toBuffer: p.baseAddress!, capacity: 4)
        s.open()
        r.record("first", s.write(a, maxLength: 4))
        r.record("status_after_first", s.streamStatus.rawValue)
        r.record("second", s.write(b, maxLength: 1))
        r.record("status_after_second", s.streamStatus.rawValue)
        r.record("has_space", s.hasSpaceAvailable)
        r.record("error_set", s.streamError != nil)
        s.close()
    }
    r.record("buffer", buffer.map { Int($0) })
}
