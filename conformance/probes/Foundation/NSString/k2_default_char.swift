// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k2_default_char(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("banana")
    let part = NSRange(location: 1, length: 4)
    let set = CharacterSet(charactersIn: "n")
    r.record("default", rng(s.rangeOfCharacter(from: set, range: part)))
    r.record("empty_options", rng(s.rangeOfCharacter(from: set, options: [], range: part)))
}
