// SPDX-License-Identifier: Apache-2.0
// Unspecified (N5): whether copy() of an NSMutableData is mutable and keeps its bytes when the original changes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_copy_immutable(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let c = m.copy() as AnyObject
    m.replaceBytes(in: NSRange(location: 0, length: 1), withBytes: [9] as [UInt8])
    r.record("copyIsMutable", c is NSMutableData)
    if let n = c as? NSData {
        r.record("copyBytes", Array(UnsafeRawBufferPointer(start: n.bytes, count: n.length)))
    } else {
        r.record("copyBytes", nil)
    }
}
