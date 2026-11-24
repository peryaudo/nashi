// SPDX-License-Identifier: Apache-2.0
// Bytes appended to the NSMutableData afterwards are not seen.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_mutable_append_later(_ r: Recorder) {
    let m = NSMutableData(bytes: [5, 6] as [UInt8], length: 2)
    let d = Data(referencing: m)
    m.append([7, 8] as [UInt8], length: 2)
    r.record("data", Array(d))
    r.record("referenceLength", m.length)
}
