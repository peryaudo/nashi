// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g6_intersectionRange_other(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    func i(_ a: NSRange, _ b: NSRange) -> [[Any]] { [rng(NSIntersectionRange(a, b)), rng(NSIntersectionRange(b, a))] }
    r.record("overlapping", i(NSRange(location: 4, length: 4), NSRange(location: 6, length: 10)))
    r.record("inside", i(NSRange(location: 3, length: 3), NSRange(location: 3, length: 1)))
    r.record("equal", i(NSRange(location: 0, length: 7), NSRange(location: 0, length: 7)))
    r.record("apart", i(NSRange(location: 10, length: 1), NSRange(location: 1, length: 1)))
    r.record("adjacent", i(NSRange(location: 5, length: 5), NSRange(location: 10, length: 1)))
    r.record("empty_inside", i(NSRange(location: 6, length: 0), NSRange(location: 3, length: 9)))
}
