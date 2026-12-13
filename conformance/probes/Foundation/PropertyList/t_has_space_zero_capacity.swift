// SPDX-License-Identifier: Apache-2.0
// N14: hasSpaceAvailable on a zero-capacity buffer output after open and after a zero-length write.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_has_space_zero_capacity(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0xEE, count: 1)
    buffer.withUnsafeMutableBufferPointer { p in
        let s = OutputStream(toBuffer: p.baseAddress!, capacity: 0)
        r.record("before_open", s.hasSpaceAvailable)
        s.open()
        r.record("after_open", s.hasSpaceAvailable)
        r.record("status_open", s.streamStatus.rawValue)
        let src: [UInt8] = [1]
        r.record("zero_count", s.write(src, maxLength: 0))
        r.record("after_zero_write", s.hasSpaceAvailable)
        r.record("status_after", s.streamStatus.rawValue)
        s.close()
    }
    r.record("byte", buffer)
}
