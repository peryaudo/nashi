// SPDX-License-Identifier: Apache-2.0
// T7: an opened empty data stream: hasBytesAvailable, a read of 4, the status and the count, then hasBytesAvailable.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_read_empty_stream(_ r: Recorder) {
    let s = InputStream(data: Data())
    s.open()
    r.record("has_before", s.hasBytesAvailable)
    r.record("status_open", s.streamStatus.rawValue)
    var buf = [UInt8](repeating: 0xAA, count: 4)
    r.record("count", s.read(&buf, maxLength: 4))
    r.record("status_after", s.streamStatus.rawValue)
    r.record("has_after", s.hasBytesAvailable)
    r.record("buf", buf.map { Int($0) })
    r.record("error_set", s.streamError != nil)
}
