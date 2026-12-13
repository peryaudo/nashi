// SPDX-License-Identifier: Apache-2.0
// T3: two small writes into a buffer of 5, then a write of 3 that does not fit whole: the counts and the buffer.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_write_two_into_buffer_then_overflow(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0xAA, count: 5)
    let a: [UInt8] = [1, 2]
    let b: [UInt8] = [3, 4]
    let c: [UInt8] = [7, 8, 9]
    buffer.withUnsafeMutableBufferPointer { p in
        let s = OutputStream(toBuffer: p.baseAddress!, capacity: 5)
        s.open()
        r.record("first", s.write(a, maxLength: 2))
        r.record("second", s.write(b, maxLength: 2))
        r.record("third", s.write(c, maxLength: 3))
        r.record("error_set", s.streamError != nil)
        s.close()
    }
    r.record("buffer", buffer.map { Int($0) })
}
