// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f2_first_and_last_occurrence_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("xyzxyzxyz")
    r.record("first", rng(s.range(of: "yz")))
    r.record("last", rng(s.range(of: "yz", options: .backwards)))
    let a = ns("bbbbb")
    r.record("overlap_forward", rng(a.range(of: "bbb")))
    r.record("overlap_backward", rng(a.range(of: "bbb", options: .backwards)))
}
