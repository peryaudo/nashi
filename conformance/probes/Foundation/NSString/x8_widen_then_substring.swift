// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x8_widen_then_substring(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let x = ns("a\u{1F600}b")
    let wide = x.rangeOfComposedCharacterSequences(for: NSRange(location: 2, length: 1))
    r.record("range", rng(wide))
    r.record("utf16", u16(x.substring(with: wide)))
}
