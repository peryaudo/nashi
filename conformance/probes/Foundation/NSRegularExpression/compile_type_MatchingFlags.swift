// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_type_MatchingFlags(_ r: Recorder) {
    let type: NSRegularExpression.MatchingFlags.Type = NSRegularExpression.MatchingFlags.self
    _ = type
    r.record("compiled", true)
}
