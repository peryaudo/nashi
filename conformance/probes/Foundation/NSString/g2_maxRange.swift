// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g2_maxRange(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    r.record("values", [NSMaxRange(NSRange(location: 3, length: 4)), NSMaxRange(NSRange(location: 0, length: 0)), NSMaxRange(NSRange(location: 5, length: 0))])
    r.record("notfound", big(NSMaxRange(NSRange(location: NSNotFound, length: 0))))
}
