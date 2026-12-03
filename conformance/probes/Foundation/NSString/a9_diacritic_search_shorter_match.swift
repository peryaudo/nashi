// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a9_diacritic_search_shorter_match(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    r.record("range", rng(ns("aeb").range(of: "e\u{301}\u{302}", options: .diacriticInsensitive)))
}
