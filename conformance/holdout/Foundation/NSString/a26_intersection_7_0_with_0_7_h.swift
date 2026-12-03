// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a26_intersection_7_0_with_0_7_h(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    r.record("range", rng(NSIntersectionRange(NSMakeRange(7, 0), NSMakeRange(0, 7))))
}
