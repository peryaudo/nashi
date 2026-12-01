// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f1_search_canonical_equivalence_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let pre = ns("ma\u{F1}ana")
    let dec = ns("man\u{303}ana")
    r.record("pre_for_dec", [rng(pre.range(of: "n\u{303}")), rng(pre.range(of: "n\u{303}", options: .literal))])
    r.record("dec_for_pre", [rng(dec.range(of: "\u{F1}")), rng(dec.range(of: "\u{F1}", options: .literal))])
    r.record("dec_for_base", [rng(dec.range(of: "n")), rng(dec.range(of: "n", options: .literal))])
}
