// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags.hitEnd.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingFlags_hitEnd(_ r: Recorder) {
    let value: NSRegularExpression.MatchingFlags = NSRegularExpression.MatchingFlags.hitEnd
    _ = value
    r.record("compiled", true)
}
