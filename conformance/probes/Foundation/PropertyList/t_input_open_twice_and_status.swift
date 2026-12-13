// SPDX-License-Identifier: Apache-2.0
// T12: an input stream: status before open, after open, after a second open, after reading all, after close.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_input_open_twice_and_status(_ r: Recorder) {
    let s = InputStream(data: Data([1]))
    r.record("initial", s.streamStatus.rawValue)
    s.open()
    r.record("open1", s.streamStatus.rawValue)
    s.open()
    r.record("open2", s.streamStatus.rawValue)
    var buf = [UInt8](repeating: 0, count: 2)
    r.record("count", s.read(&buf, maxLength: 2))
    r.record("after_read", s.streamStatus.rawValue)
    s.close()
    r.record("closed", s.streamStatus.rawValue)
}
