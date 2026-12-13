// SPDX-License-Identifier: Apache-2.0
// N14: hasSpaceAvailable on a buffer output before open, after open, after a partial fill, when full and after close.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_has_space_buffer_states(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0, count: 4)
    buffer.withUnsafeMutableBufferPointer { p in
        let s = OutputStream(toBuffer: p.baseAddress!, capacity: 4)
        r.record("before_open", s.hasSpaceAvailable)
        s.open()
        r.record("after_open", s.hasSpaceAvailable)
        let two: [UInt8] = [1, 2]
        r.record("partial_count", s.write(two, maxLength: 2))
        r.record("after_partial", s.hasSpaceAvailable)
        r.record("fill_count", s.write(two, maxLength: 2))
        r.record("when_full", s.hasSpaceAvailable)
        s.close()
        r.record("after_close", s.hasSpaceAvailable)
    }
}
