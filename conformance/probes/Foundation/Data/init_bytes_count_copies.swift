// SPDX-License-Identifier: Apache-2.0
// Interaction: changing the source memory afterwards leaves the buffer as it was.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_count_copies(_ r: Recorder) {
    let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 3)
    p[0] = 1; p[1] = 2; p[2] = 3
    let d = Data(bytes: p, count: 3)
    p[0] = 99
    r.record("bytes", Array(d))
    p.deallocate()
}
