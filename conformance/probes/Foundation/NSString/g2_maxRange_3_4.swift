// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g2_maxRange_3_4(_ r: Recorder) {
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    r.record("max", big(NSMaxRange(NSRange(location: 3, length: 4))))
}
