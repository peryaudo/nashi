// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f1_search_canonical_equivalence(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let pre = ns("caf\u{E9}!")
    let dec = ns("cafe\u{301}!")
    r.record("pre_for_dec", [rng(pre.range(of: "e\u{301}")), rng(pre.range(of: "e\u{301}", options: .literal))])
    r.record("dec_for_pre", [rng(dec.range(of: "\u{E9}")), rng(dec.range(of: "\u{E9}", options: .literal))])
    r.record("dec_for_base", [rng(dec.range(of: "e")), rng(dec.range(of: "e", options: .literal))])
}
