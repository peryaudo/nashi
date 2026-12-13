// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags.completed.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingFlags_completed(_ r: Recorder) {
    let value: NSRegularExpression.MatchingFlags = NSRegularExpression.MatchingFlags.completed
    _ = value
    r.record("compiled", true)
}
