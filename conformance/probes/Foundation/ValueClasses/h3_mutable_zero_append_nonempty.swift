// SPDX-License-Identifier: Apache-2.0
// H3: hash of a non-empty NSMutableData before and after the byte 0 is appended: changed or not.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_h3_mutable_zero_append_nonempty(_ r: Recorder) {
    let m = NSMutableData(bytes: [7, 8] as [UInt8], length: 2)
    let before = m.hash
    m.append([0] as [UInt8], length: 1)
    r.record("changed", before != m.hash)
}
