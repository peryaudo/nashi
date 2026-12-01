// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t1_appending_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func scal(_ s: String) -> [Int] { s.unicodeScalars.map { Int($0.value) } }
    r.record("plain", ns("1").appending("23"))
    r.record("empty_argument", ns("xyz").appending(""))
    r.record("empty_receiver", ns("").appending("q"))
    let high: [UInt16] = [0xD800]
    let lone = NSString(characters: high, length: high.count)
    let joined = lone.appending("yz")
    r.record("lone_high_utf16", u16(joined))
    r.record("lone_high_scalars", scal(joined))
    r.record("combining", u16(ns("no").appending("\u{308}")))
}
