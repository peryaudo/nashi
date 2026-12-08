// SPDX-License-Identifier: Apache-2.0
// Q6: mutableCopy() of an NSData bridged from a Data of 100 bytes, the copy changed: the value and the copy.
import Foundation
import ProbeKit

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_q6_mutable_copy_of_bridged(_ r: Recorder) {
    let value = Data(seq(100))
    let b = value as NSData
    let c = b.mutableCopy() as AnyObject
    r.record("is_mutable", c is NSMutableData)
    (c as? NSMutableData)?.mutableBytes.storeBytes(of: 0, toByteOffset: 0, as: UInt8.self)
    r.record("value_first", Int(value[0]))
    r.record("object_first", Int(b[0]))
    r.record("copy_first", (c as? NSData).map { Int($0[0]) })
}
