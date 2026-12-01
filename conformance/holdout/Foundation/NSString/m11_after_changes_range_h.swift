// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m11_after_changes_range_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let m = NSMutableString(string: "abc")
    m.append("de")
    m.replaceCharacters(in: NSRange(location: 0, length: 1), with: "A")
    let s = ns("Abcde")
    r.record("range", rng(m.range(of: "cd")))
}
