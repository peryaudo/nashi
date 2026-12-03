// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a10_hash_mutable_equal_1000(_ r: Recorder) {
    let u: [UInt16] = (0..<1000).map { UInt16(0x61 + $0 % 26) }
    let s = String(decoding: u, as: UTF16.self)
    let m = NSMutableString(string: "")
    m.append(s)
    r.record("equal", NSString(string: s).hash == m.hash)
}
