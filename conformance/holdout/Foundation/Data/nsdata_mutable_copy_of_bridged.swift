// SPDX-License-Identifier: Apache-2.0
// Unspecified (N5): mutableCopy() of a converted Data is an NSMutableData whose change leaves the value alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_mutable_copy_of_bridged(_ r: Recorder) {
    let d = Data(repeating: 5, count: 50)
    let n = d as NSData
    let c = n.mutableCopy() as AnyObject
    r.record("isMutable", c is NSMutableData)
    if let m = c as? NSMutableData {
        m.replaceBytes(in: NSRange(location: 0, length: 1), withBytes: [9] as [UInt8])
        r.record("copyFirst", Int(m.bytes.load(as: UInt8.self)))
    } else {
        r.record("copyFirst", nil)
    }
    r.record("valueFirst", Int(d[0]))
    r.record("objectFirst", Int(n.bytes.load(as: UInt8.self)))
}
