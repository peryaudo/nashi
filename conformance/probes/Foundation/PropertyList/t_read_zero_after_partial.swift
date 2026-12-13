// SPDX-License-Identifier: Apache-2.0
// N15: after a partial read of a data input, reads of length 0, -1 and Int.min: the counts, the status and the next ordinary read.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_read_zero_after_partial(_ r: Recorder) {
    let s = InputStream(data: Data([1, 2, 3]))
    s.open()
    var buf = [UInt8](repeating: 0xAA, count: 3)
    r.record("first", s.read(&buf, maxLength: 1))
    r.record("zero", s.read(&buf, maxLength: 0))
    r.record("status_zero", s.streamStatus.rawValue)
    r.record("minus_one", s.read(&buf, maxLength: -1))
    r.record("status_minus_one", s.streamStatus.rawValue)
    r.record("int_min", s.read(&buf, maxLength: Int.min))
    r.record("status_int_min", s.streamStatus.rawValue)
    r.record("error_set", s.streamError != nil)
    r.record("next", s.read(&buf, maxLength: 3))
    r.record("bytes", buf)
}
