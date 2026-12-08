// SPDX-License-Identifier: Apache-2.0
// Unspecified (N8): whether Data(referencing:) of a 1000-byte NSMutableData sees a later append.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_large_mutable_later_append(_ r: Recorder) {
    let m = NSMutableData(bytes: [UInt8](repeating: 1, count: 1000), length: 1000)
    let d = Data(referencing: m)
    m.append([9] as [UInt8], length: 1)
    r.record("count", d.count)
    r.record("valueLast", Int(d[d.count - 1]))
    r.record("referenceLength", m.length)
}
