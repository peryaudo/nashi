// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a33_hash_value_lone_high_surrogate(_ r: Recorder) {
    // A33: the value of hash, recorded as a String (word-sized).
    let u: [UInt16] = [0xD800]
    let c = NSString(characters: u, length: u.count)
    r.record("characters", String(c.hash))
    let m = c.mutableCopy() as! NSMutableString
    r.record("mutable_copy", String(m.hash))
}
