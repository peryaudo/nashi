// SPDX-License-Identifier: Apache-2.0
// The reference is copied: a later change of an NSMutableData is not seen.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_mutable_source_later_change(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let d = Data(referencing: m)
    m.replaceBytes(in: NSRange(location: 0, length: 1), withBytes: [9] as [UInt8])
    r.record("data", Array(d))
    r.record("referenceFirstByte", m.bytes.load(as: UInt8.self))
}
