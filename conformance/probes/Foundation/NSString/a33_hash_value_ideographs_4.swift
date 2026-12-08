// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a33_hash_value_ideographs_4(_ r: Recorder) {
    // A33: the value of hash, recorded as a String (word-sized).
    let u: [UInt16] = [0x65E5, 0x672C, 0x8A9E, 0x5B57]
    let c = NSString(characters: u, length: u.count)
    r.record("characters", String(c.hash))
    let m = NSMutableString(string: "")
    m.append(c as String)
    r.record("mutable", String(m.hash))
    let s = String(decoding: u, as: UTF16.self)
    r.record("string", String(NSString(string: s).hash))
    let t = String(decoding: u, as: UTF16.self)
    r.record("cast", String((t as NSString).hash))
}
