// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t1_appending(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func scal(_ s: String) -> [Int] { s.unicodeScalars.map { Int($0.value) } }
    r.record("plain", ns("foo").appending("bar"))
    r.record("empty_argument", ns("foo").appending(""))
    r.record("empty_receiver", ns("").appending("bar"))
    let high: [UInt16] = [0x61, 0xD83D]
    let lone = NSString(characters: high, length: high.count)
    let joined = lone.appending("x")
    r.record("lone_high_utf16", u16(joined))
    r.record("lone_high_scalars", scal(joined))
    r.record("combining", u16(ns("te").appending("\u{301}")))
}
