// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f6_search_options(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    r.record("case", rng(ns("Hello").range(of: "LL", options: .caseInsensitive)))
    r.record("sharp_s", rng(ns("stra\u{DF}e").range(of: "SS", options: .caseInsensitive)))
    r.record("diacritic", rng(ns("r\u{E9}sum\u{E9}").range(of: "sume", options: .diacriticInsensitive)))
    r.record("width", rng(ns("x\u{FF41}\u{FF42}").range(of: "ab", options: .widthInsensitive)))
    r.record("numeric", [rng(ns("a007").range(of: "7", options: .numeric)), rng(ns("a007").range(of: "7"))])
}
