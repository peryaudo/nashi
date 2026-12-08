// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a33_hash_value_y_umlaut_xyz_h(_ r: Recorder) {
    // A33: the value of hash, recorded as a String (word-sized).
    let u: [UInt16] = [0xFF, 0x78, 0x79, 0x7A]
    let c = NSString(characters: u, length: u.count)
    r.record("characters", String(c.hash))
    let m = NSMutableString(string: "")
    m.append(c as String)
    r.record("mutable", String(m.hash))
    let s = String(decoding: u, as: UTF16.self)
    r.record("string", String(NSString(string: s).hash))
}
