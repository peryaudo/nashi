// SPDX-License-Identifier: Apache-2.0
// Q6: copy() of an NSData bridged from a Data of 30 bytes: identical to the receiver, equal.
import Foundation
import ProbeKit

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_q6_copy_of_bridged_other(_ r: Recorder) {
    let b = Data(seq(30)) as NSData
    let c = b.copy() as AnyObject
    r.record("identical", c === b)
    r.record("equal", b.isEqual(c))
}
