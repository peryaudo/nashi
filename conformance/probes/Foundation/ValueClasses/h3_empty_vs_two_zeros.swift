// SPDX-License-Identifier: Apache-2.0
// H3: hash of an empty NSData and of an NSData of the two bytes 0, 0: equal or not.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_h3_empty_vs_two_zeros(_ r: Recorder) {
    let a = NSData()
    let b = NSData(bytes: [0, 0] as [UInt8], length: 2)
    r.record("equal_hash", a.hash == b.hash)
}
