// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g5_unionRange(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    func u(_ a: NSRange, _ b: NSRange) -> [[Any]] { [rng(NSUnionRange(a, b)), rng(NSUnionRange(b, a))] }
    r.record("overlapping", u(NSRange(location: 0, length: 5), NSRange(location: 3, length: 5)))
    r.record("inside", u(NSRange(location: 0, length: 10), NSRange(location: 2, length: 3)))
    r.record("apart", u(NSRange(location: 0, length: 2), NSRange(location: 5, length: 2)))
    r.record("adjacent", u(NSRange(location: 0, length: 2), NSRange(location: 2, length: 2)))
    r.record("empty_apart", u(NSRange(location: 0, length: 0), NSRange(location: 5, length: 2)))
    r.record("two_empty", u(NSRange(location: 1, length: 0), NSRange(location: 4, length: 0)))
}
