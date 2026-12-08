// SPDX-License-Identifier: Apache-2.0
// H3: hash of an NSData of one byte 0 and of one of two bytes 0, 0: equal or not.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_h3_one_zero_vs_two_zeros(_ r: Recorder) {
    let a = NSData(bytes: [0] as [UInt8], length: 1)
    let b = NSData(bytes: [0, 0] as [UInt8], length: 2)
    r.record("equal_hash", a.hash == b.hash)
}
