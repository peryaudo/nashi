// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g1_range_init(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let e = NSRange()
    r.record("empty", rng(e))
    let a = NSRange(location: 3, length: 4)
    let b = NSMakeRange(3, 4)
    r.record("fields", [rng(a), rng(b)])
    r.record("equal", [NSEqualRanges(a, b), a == b])
}
