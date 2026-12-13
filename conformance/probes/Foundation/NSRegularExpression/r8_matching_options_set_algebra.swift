// SPDX-License-Identifier: Apache-2.0
// Set operations on the option set.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_matching_options_set_algebra(_ r: Recorder) {
    var s: NSRegularExpression.MatchingOptions = [.anchored, .reportCompletion]
    r.record("raw", s.rawValue)
    r.record("contains", [s.contains(.anchored), s.contains(.withTransparentBounds)])
    s.insert(.withTransparentBounds)
    s.remove(.anchored)
    r.record("after", s.rawValue)
    r.record("intersection", s.intersection([.anchored, .withTransparentBounds]).rawValue)
    r.record("empty", NSRegularExpression.MatchingOptions().rawValue)
}
