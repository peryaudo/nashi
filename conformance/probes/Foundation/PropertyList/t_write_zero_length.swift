// SPDX-License-Identifier: Apache-2.0
// T4: a write of maxLength 0 to an open memory stream: the count, the status and the data held.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_write_zero_length(_ r: Recorder) {
    let s = OutputStream(toMemory: ())
    s.open()
    let src: [UInt8] = [1]
    r.record("count", s.write(src, maxLength: 0))
    r.record("status", s.streamStatus.rawValue)
    r.record("error_set", s.streamError != nil)
    let d = s.property(forKey: .dataWrittenToMemoryStreamKey) as? Data
    r.record("data_count", d?.count)
    s.close()
}
