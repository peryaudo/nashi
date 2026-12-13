// SPDX-License-Identifier: Apache-2.0
// T6: an output stream opened twice, then closed twice: the status after each step.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_output_open_twice_and_status(_ r: Recorder) {
    let s = OutputStream(toMemory: ())
    r.record("initial", s.streamStatus.rawValue)
    s.open()
    r.record("open1", s.streamStatus.rawValue)
    s.open()
    r.record("open2", s.streamStatus.rawValue)
    let src: [UInt8] = [5]
    r.record("write", s.write(src, maxLength: 1))
    s.close()
    r.record("close1", s.streamStatus.rawValue)
    s.close()
    r.record("close2", s.streamStatus.rawValue)
}
