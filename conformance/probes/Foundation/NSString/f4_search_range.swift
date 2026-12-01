// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f4_search_range(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("abcabc")
    r.record("from_2", rng(s.range(of: "bc", options: [], range: NSRange(location: 2, length: 4))))
    r.record("ends_outside", rng(s.range(of: "bc", options: [], range: NSRange(location: 0, length: 2))))
    r.record("exact", rng(s.range(of: "bc", options: [], range: NSRange(location: 1, length: 2))))
    r.record("empty_middle", rng(s.range(of: "bc", options: [], range: NSRange(location: 3, length: 0))))
    r.record("empty_end", rng(s.range(of: "bc", options: [], range: NSRange(location: 6, length: 0))))
    r.record("anchored_range", rng(s.range(of: "abc", options: .anchored, range: NSRange(location: 3, length: 3))))
    r.record("anchored_backwards_range", rng(s.range(of: "abc", options: [.anchored, .backwards], range: NSRange(location: 0, length: 3))))
}
