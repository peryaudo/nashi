// SPDX-License-Identifier: Apache-2.0
// U1: twenty %d arguments.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_twenty_args(_ r: Recorder) {
    let format = Array(repeating: "%d", count: 20).joined(separator: " ")
    NSLog(format, Int32(1), Int32(2), Int32(3), Int32(4), Int32(5), Int32(6), Int32(7), Int32(8), Int32(9), Int32(10), Int32(11), Int32(12), Int32(13), Int32(14), Int32(15), Int32(16), Int32(17), Int32(18), Int32(19), Int32(20))
    r.record("returned", true)
}
