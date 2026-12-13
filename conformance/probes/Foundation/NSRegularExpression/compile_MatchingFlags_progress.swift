// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags.progress.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingFlags_progress(_ r: Recorder) {
    let value: NSRegularExpression.MatchingFlags = NSRegularExpression.MatchingFlags.progress
    _ = value
    r.record("compiled", true)
}
