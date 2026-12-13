// SPDX-License-Identifier: Apache-2.0
// Set operations on the option set.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_checking_type_set_algebra(_ r: Recorder) {
    var s: NSTextCheckingResult.CheckingType = [.date, .link]
    r.record("raw", s.rawValue)
    r.record("contains", [s.contains(.date), s.contains(.regularExpression)])
    s.insert(.regularExpression)
    s.remove(.date)
    r.record("after", s.rawValue)
    r.record("intersection", s.intersection([.date, .regularExpression]).rawValue)
    r.record("empty", NSTextCheckingResult.CheckingType().rawValue)
}
