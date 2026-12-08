// SPDX-License-Identifier: Apache-2.0
// O1: .reverse and .longestEffectiveRangeNotRequired share no member.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_o1_distinct(_ r: Recorder) {
    r.record("disjoint", NSAttributedString.EnumerationOptions.reverse.isDisjoint(with: .longestEffectiveRangeNotRequired))
}
