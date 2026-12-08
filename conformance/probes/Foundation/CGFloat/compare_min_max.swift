// SPDX-License-Identifier: Apache-2.0
// Swift.min/max and minimum/maximum with NaN.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compare_min_max(_ r: Recorder) {
    r.record("minOneNan", String(Double(bitPattern: UInt64(Swift.min(CGFloat(1), CGFloat.nan).bitPattern))))
    r.record("maxNanOne", String(Double(bitPattern: UInt64(Swift.max(CGFloat.nan, CGFloat(1)).bitPattern))))
    r.record("minimum", String(Double(bitPattern: UInt64(CGFloat.minimum(.nan, 1).bitPattern))))
    r.record("maximum", String(Double(bitPattern: UInt64(CGFloat.maximum(-0.0, 0).bitPattern))))
}
