// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f5_empty_argument_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("\u{1F600}")
    let e = ns("")
    r.record("nonempty", [rng(s.range(of: "")), rng(s.range(of: "", options: .backwards)), rng(s.range(of: "", options: .anchored))])
    r.record("empty", [rng(e.range(of: "")), rng(e.range(of: "", options: .backwards)), rng(e.range(of: "", options: .anchored))])
    r.record("contains", [s.contains(""), e.contains("")])
}
