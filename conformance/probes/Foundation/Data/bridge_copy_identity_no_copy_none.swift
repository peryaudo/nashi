// SPDX-License-Identifier: Apache-2.0
// Unspecified (N6): whether copy() of a converted 100-byte Data given without copying with .none is the same object.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_copy_identity_no_copy_none(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 100, alignment: 1)
    p.initializeMemory(as: UInt8.self, repeating: 1, count: 100)
    do {
        let d = Data(bytesNoCopy: p, count: 100, deallocator: .none)
        let n = d as NSData
        let c = n.copy() as AnyObject
        withExtendedLifetime((d, n, c)) {
            r.record("sameObject", c === n)
            r.record("copyLength", (c as? NSData)?.length)
        }
    }
    p.deallocate()
}
