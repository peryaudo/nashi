// SPDX-License-Identifier: Apache-2.0
// Unspecified (N5): whether mutableCopy() of an NSData is an NSMutableData whose change leaves the original alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_mutable_copy(_ r: Recorder) {
    let n = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let c = n.mutableCopy() as AnyObject
    r.record("isMutable", c is NSMutableData)
    if let m = c as? NSMutableData {
        m.append([4] as [UInt8], length: 1)
        r.record("copyLength", m.length)
    } else {
        r.record("copyLength", nil)
    }
    r.record("originalLength", n.length)
}
