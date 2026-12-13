// SPDX-License-Identifier: Apache-2.0
// T10: a read with a negative maxLength: the count, the status, the error, and the next ordinary read.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_read_negative_length(_ r: Recorder) {
    let s = InputStream(data: Data([1, 2, 3]))
    s.open()
    var buf = [UInt8](repeating: 0xAA, count: 3)
    r.record("count", s.read(&buf, maxLength: -1))
    r.record("status", s.streamStatus.rawValue)
    r.record("error_set", s.streamError != nil)
    r.record("next", s.read(&buf, maxLength: 3))
}
