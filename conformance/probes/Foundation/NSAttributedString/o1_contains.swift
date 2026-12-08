// SPDX-License-Identifier: Apache-2.0
// O1: [.reverse] contains .reverse and not .longestEffectiveRangeNotRequired.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_o1_contains(_ r: Recorder) {
    let o: NSAttributedString.EnumerationOptions = [.reverse]
    r.record("reverse", o.contains(.reverse))
    r.record("longest", o.contains(.longestEffectiveRangeNotRequired))
}
