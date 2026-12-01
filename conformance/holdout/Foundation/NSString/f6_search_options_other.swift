// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f6_search_options_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    r.record("case", rng(ns("WORLD").range(of: "rl", options: .caseInsensitive)))
    r.record("sharp_s", rng(ns("\u{DF}x").range(of: "ss", options: .caseInsensitive)))
    r.record("diacritic", rng(ns("na\u{EF}ve").range(of: "aiv", options: .diacriticInsensitive)))
    r.record("width", rng(ns("\u{FF58}\u{FF59}z").range(of: "xy", options: .widthInsensitive)))
    r.record("numeric", [rng(ns("v010").range(of: "10", options: .numeric)), rng(ns("v010").range(of: "10"))])
}
