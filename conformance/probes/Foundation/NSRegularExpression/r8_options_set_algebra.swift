// SPDX-License-Identifier: Apache-2.0
// Set operations on the option set.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_options_set_algebra(_ r: Recorder) {
    var s: NSRegularExpression.Options = [.caseInsensitive, .anchorsMatchLines]
    r.record("raw", s.rawValue)
    r.record("contains", [s.contains(.caseInsensitive), s.contains(.useUnicodeWordBoundaries)])
    s.insert(.useUnicodeWordBoundaries)
    s.remove(.caseInsensitive)
    r.record("after", s.rawValue)
    r.record("intersection", s.intersection([.caseInsensitive, .useUnicodeWordBoundaries]).rawValue)
    r.record("subset", s.isSubset(of: [.anchorsMatchLines, .useUnicodeWordBoundaries]))
    r.record("symmetric_difference", s.symmetricDifference([.anchorsMatchLines]).rawValue)
    r.record("union", s.union([.ignoreMetacharacters]).rawValue)
    r.record("empty", NSRegularExpression.Options().rawValue)
}
