// SPDX-License-Identifier: Apache-2.0
// O1: the behavior of the public probe o1_contains, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_o1_contains_other(_ r: Recorder) {
    let o: NSAttributedString.EnumerationOptions = [.longestEffectiveRangeNotRequired]
    r.record("reverse", o.contains(.reverse))
    r.record("longest", o.contains(.longestEffectiveRangeNotRequired))
}
