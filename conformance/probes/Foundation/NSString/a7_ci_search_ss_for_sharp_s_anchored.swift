// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a7_ci_search_ss_for_sharp_s_anchored(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    r.record("range", rng(ns("ss").range(of: "\u{DF}", options: [.caseInsensitive, .anchored])))
}
