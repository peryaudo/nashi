// SPDX-License-Identifier: Apache-2.0
// Double(cg) is exact for every CGFloat on a 64-bit target.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_convert_to_double(_ r: Recorder) {
    let tenth = CGFloat(0.1)
    r.record("tenthBits", Double(tenth).bitPattern)
    r.record("greatestBits", Double(CGFloat.greatestFiniteMagnitude).bitPattern)
    r.record("negZeroBits", Double(-CGFloat(0)).bitPattern)
    r.record("infinity", Double(CGFloat.infinity) == Double.infinity)
    r.record("nan", Double(CGFloat.nan).isNaN)
    r.record("leastNonzeroBits", Double(CGFloat.leastNonzeroMagnitude).bitPattern)
}
