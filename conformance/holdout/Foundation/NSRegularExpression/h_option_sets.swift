// SPDX-License-Identifier: Apache-2.0
// Set operations on the option sets.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_option_sets(_ r: Recorder) {
    var o: NSRegularExpression.Options = [.ignoreMetacharacters]
    o.formUnion([.dotMatchesLineSeparators])
    r.record("raw", o.rawValue)
    r.record("subset", o.isSubset(of: [.ignoreMetacharacters, .dotMatchesLineSeparators, .caseInsensitive]))
    r.record("difference", o.symmetricDifference([.ignoreMetacharacters]).rawValue)
    r.record("types", NSTextCheckingResult.CheckingType(rawValue: 1 << 40).union(.link).rawValue)
}
