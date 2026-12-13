// SPDX-License-Identifier: Apache-2.0
// Compile: constants of NSRegularExpression.MatchingFlags.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_matching_flags_constants(_ r: Recorder) {
    let set: NSRegularExpression.MatchingFlags = [.hitEnd, .internalError]
    _ = set.rawValue
    r.record("compiled", true)
}
