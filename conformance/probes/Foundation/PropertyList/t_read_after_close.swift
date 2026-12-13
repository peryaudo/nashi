// SPDX-License-Identifier: Apache-2.0
// T11: a read from a data stream after close: the count, the status, the error and hasBytesAvailable.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_read_after_close(_ r: Recorder) {
    let s = InputStream(data: Data([1, 2, 3]))
    s.open()
    s.close()
    var buf = [UInt8](repeating: 0xAA, count: 3)
    r.record("count", s.read(&buf, maxLength: 3))
    r.record("status", s.streamStatus.rawValue)
    r.record("has", s.hasBytesAvailable)
    r.record("error_set", s.streamError != nil)
}
