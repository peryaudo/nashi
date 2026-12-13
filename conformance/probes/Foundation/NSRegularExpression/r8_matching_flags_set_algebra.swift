// SPDX-License-Identifier: Apache-2.0
// Set operations on the option set.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_matching_flags_set_algebra(_ r: Recorder) {
    var s: NSRegularExpression.MatchingFlags = [.completed, .hitEnd]
    r.record("raw", s.rawValue)
    r.record("contains", [s.contains(.completed), s.contains(.requiredEnd)])
    s.insert(.requiredEnd)
    s.remove(.completed)
    r.record("after", s.rawValue)
    r.record("intersection", s.intersection([.completed, .requiredEnd]).rawValue)
    r.record("empty", NSRegularExpression.MatchingFlags().rawValue)
}
