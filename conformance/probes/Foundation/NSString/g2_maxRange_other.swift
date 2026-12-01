// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g2_maxRange_other(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    r.record("values", [NSMaxRange(NSRange(location: 10, length: 1)), NSMaxRange(NSRange(location: 0, length: 12)), NSMaxRange(NSRange(location: 99, length: 0))])
    r.record("notfound", big(NSMaxRange(NSRange(location: NSNotFound, length: 0))))
}
