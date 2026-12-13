// SPDX-License-Identifier: Apache-2.0
// T9: a read of maxLength 0 from a stream with bytes left: the count, the status and the bytes still available.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_read_maxlength_zero(_ r: Recorder) {
    let s = InputStream(data: Data([1, 2, 3]))
    s.open()
    var buf = [UInt8](repeating: 0xAA, count: 3)
    r.record("count", s.read(&buf, maxLength: 0))
    r.record("status", s.streamStatus.rawValue)
    r.record("has", s.hasBytesAvailable)
    r.record("buf", buf.map { Int($0) })
    r.record("next", s.read(&buf, maxLength: 3))
}
