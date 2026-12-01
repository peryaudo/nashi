// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f3_anchored_search_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("xyzzy")
    let both: NSString.CompareOptions = [.anchored, .backwards]
    r.record("anchored_start", rng(s.range(of: "xy", options: .anchored)))
    r.record("anchored_inside", rng(s.range(of: "zy", options: .anchored)))
    r.record("anchored_backwards", rng(s.range(of: "zzy", options: both)))
    r.record("anchored_backwards_miss", rng(s.range(of: "xy", options: both)))
    r.record("guide_examples", [rng(ns("Tomato").range(of: "TOM", options: [.anchored, .caseInsensitive])), rng(ns("potato").range(of: "TO", options: [.anchored, .caseInsensitive, .backwards]))])
}
