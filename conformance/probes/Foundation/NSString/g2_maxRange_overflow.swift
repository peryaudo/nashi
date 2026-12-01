// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g2_maxRange_overflow(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    let x = NSRange(location: NSNotFound, length: 1)
    r.record("location_is_notfound", x.location == NSNotFound)
    r.record("max", big(NSMaxRange(x)))
}
