// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags.requiredEnd.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingFlags_requiredEnd(_ r: Recorder) {
    let value: NSRegularExpression.MatchingFlags = NSRegularExpression.MatchingFlags.requiredEnd
    _ = value
    r.record("compiled", true)
}
