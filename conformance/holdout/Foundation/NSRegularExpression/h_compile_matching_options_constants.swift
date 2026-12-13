// SPDX-License-Identifier: Apache-2.0
// Compile: constants of NSRegularExpression.MatchingOptions.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_matching_options_constants(_ r: Recorder) {
    let set: NSRegularExpression.MatchingOptions = [.anchored, .reportProgress]
    _ = set.rawValue
    r.record("compiled", true)
}
