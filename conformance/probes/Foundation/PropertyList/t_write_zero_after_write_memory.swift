// SPDX-License-Identifier: Apache-2.0
// N15: a zero-length write to an open memory stream after a one-byte write: the counts, the status and the data held.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_write_zero_after_write_memory(_ r: Recorder) {
    let s = OutputStream(toMemory: ())
    s.open()
    let src: [UInt8] = [7, 8]
    r.record("first_count", s.write(src, maxLength: 1))
    r.record("status_before", s.streamStatus.rawValue)
    r.record("zero_count", s.write(src, maxLength: 0))
    r.record("status_after", s.streamStatus.rawValue)
    r.record("error_set", s.streamError != nil)
    r.record("has_space", s.hasSpaceAvailable)
    let d = s.property(forKey: .dataWrittenToMemoryStreamKey) as? Data
    r.record("data", d.map { [UInt8]($0) })
    s.close()
}
