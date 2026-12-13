// SPDX-License-Identifier: Apache-2.0
// N15: a zero-length write to an open fixed-buffer stream after a one-byte write: the counts, the status and the bytes held.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_write_zero_after_write_buffer(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0xEE, count: 4)
    buffer.withUnsafeMutableBufferPointer { p in
        let s = OutputStream(toBuffer: p.baseAddress!, capacity: 4)
        s.open()
        let src: [UInt8] = [7, 8]
        r.record("first_count", s.write(src, maxLength: 1))
        r.record("status_before", s.streamStatus.rawValue)
        r.record("zero_count", s.write(src, maxLength: 0))
        r.record("status_after", s.streamStatus.rawValue)
        r.record("error_set", s.streamError != nil)
        r.record("has_space", s.hasSpaceAvailable)
        s.close()
    }
    r.record("bytes", buffer)
}
