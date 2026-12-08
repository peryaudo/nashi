// SPDX-License-Identifier: Apache-2.0
// H3: hash of an empty NSMutableData before and after a byte is appended: changed or not.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_h3_mutable_after_append_other(_ r: Recorder) {
    let m = NSMutableData()
    let before = m.hash
    m.append([0] as [UInt8], length: 1)
    r.record("changed", before != m.hash)
}
