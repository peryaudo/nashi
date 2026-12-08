// SPDX-License-Identifier: Apache-2.0
// Unspecified (N8): whether Data(referencing:) of a 1000-byte NSMutableData sees a later replaceBytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_large_mutable_later_change(_ r: Recorder) {
    let m = NSMutableData(bytes: [UInt8](repeating: 1, count: 1000), length: 1000)
    let d = Data(referencing: m)
    m.replaceBytes(in: NSRange(location: 0, length: 1), withBytes: [9] as [UInt8])
    r.record("valueFirst", Int(d[0]))
    r.record("count", d.count)
    r.record("referenceFirst", Int(m.bytes.load(as: UInt8.self)))
}
