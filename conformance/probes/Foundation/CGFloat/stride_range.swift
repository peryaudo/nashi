// SPDX-License-Identifier: Apache-2.0
// Ranges of CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_stride_range(_ r: Recorder) {
    let range = CGFloat(0)...CGFloat(1)
    r.record("containsHalf", range.contains(0.5))
    r.record("containsNan", range.contains(.nan))
    r.record("containsMinusZero", range.contains(-0.0))
    r.record("halfOpenEmpty", (CGFloat(1)..<CGFloat(1)).isEmpty)
}
