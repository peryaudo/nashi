// SPDX-License-Identifier: Apache-2.0
// K1: a match count of an expression made with no argument.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k1_no_argument_regex_count(_ r: Recorder) {
    r.record("count", NSRegularExpression().numberOfMatches(in: "abc", range: NSRange(location: 0, length: 3)))
}
