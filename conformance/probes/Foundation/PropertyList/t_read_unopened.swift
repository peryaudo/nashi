// SPDX-License-Identifier: Apache-2.0
// T13: a read from a data stream never opened: the count, the status and hasBytesAvailable.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_read_unopened(_ r: Recorder) {
    let s = InputStream(data: Data([1, 2, 3]))
    var buf = [UInt8](repeating: 0xAA, count: 3)
    r.record("count", s.read(&buf, maxLength: 3))
    r.record("status", s.streamStatus.rawValue)
    r.record("has", s.hasBytesAvailable)
}
