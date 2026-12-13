// SPDX-License-Identifier: Apache-2.0
// T5: a write to a memory stream after close: the count, the status and the error.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_write_after_close(_ r: Recorder) {
    let s = OutputStream(toMemory: ())
    s.open()
    s.close()
    let src: [UInt8] = [1, 2, 3]
    r.record("count", s.write(src, maxLength: 3))
    r.record("status", s.streamStatus.rawValue)
    r.record("error_set", s.streamError != nil)
    let d = s.property(forKey: .dataWrittenToMemoryStreamKey) as? Data
    r.record("data_count", d?.count)
}
