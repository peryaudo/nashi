// SPDX-License-Identifier: Apache-2.0
// Unspecified (N5): mutableCopy() of the object a 30-byte slice not starting at 0 converts to, its change leaving the value alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_mutable_copy_of_bridged_slice(_ r: Recorder) {
    let whole = Data((0..<60).map { UInt8($0) })
    let d = whole[10..<40]
    let n = d as NSData
    let c = n.mutableCopy() as AnyObject
    r.record("isMutable", c is NSMutableData)
    if let m = c as? NSMutableData {
        r.record("copyLength", m.length)
        r.record("copyFirst", Int(m.bytes.load(as: UInt8.self)))
        m.replaceBytes(in: NSRange(location: 0, length: 1), withBytes: [99] as [UInt8])
        r.record("copyFirstAfter", Int(m.bytes.load(as: UInt8.self)))
    } else {
        r.record("copyLength", nil)
    }
    r.record("valueFirst", Int(d.first ?? 255))
    r.record("objectLength", n.length)
}
