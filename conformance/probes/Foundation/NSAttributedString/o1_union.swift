// SPDX-License-Identifier: Apache-2.0
// O1: .reverse union .longestEffectiveRangeNotRequired equals the array literal of both.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_o1_union(_ r: Recorder) {
    let a = NSAttributedString.EnumerationOptions.reverse.union(.longestEffectiveRangeNotRequired)
    let b: NSAttributedString.EnumerationOptions = [.reverse, .longestEffectiveRangeNotRequired]
    r.record("equal", a == b)
}
