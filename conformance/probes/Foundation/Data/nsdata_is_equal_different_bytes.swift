// SPDX-License-Identifier: Apache-2.0
// Boundary: isEqual(_:) of NSData objects that differ in the last byte, in length, and of two empty ones.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_is_equal_different_bytes(_ r: Recorder) {
    let a = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let b = NSData(bytes: [1, 2, 4] as [UInt8], length: 3)
    let c = NSData(bytes: [1, 2, 3] as [UInt8], length: 2)
    let e1 = NSData()
    let e2 = NSData(bytes: nil, length: 0)
    withExtendedLifetime((a, b, c, e1, e2)) {
        r.record("lastByteDiffers", a.isEqual(b))
        r.record("lengthDiffers", a.isEqual(c))
        r.record("bothEmpty", e1.isEqual(e2))
    }
}
