// SPDX-License-Identifier: Apache-2.0
// T1: a direct write of 8 bytes into a buffer stream with room for 5: the count, the error, the status, and the buffer content.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_write_partial_short_buffer(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0xAA, count: 5)
    let src: [UInt8] = [1, 2, 3, 4, 5, 6, 7, 8]
    let n: Int = buffer.withUnsafeMutableBufferPointer { p in
        let s = OutputStream(toBuffer: p.baseAddress!, capacity: 5)
        s.open()
        let n = s.write(src, maxLength: 8)
        r.record("status", s.streamStatus.rawValue)
        r.record("error_set", s.streamError != nil)
        s.close()
        return n
    }
    r.record("count", n)
    r.record("buffer", buffer.map { Int($0) })
}
