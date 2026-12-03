// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a27_search_lone_high_surrogate_argument(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    let h = fromu([0xD83D]) as String
    r.record("argument", u16(h))
    r.record("range", rng(ns("x\u{1F600}y").range(of: h)))
}
