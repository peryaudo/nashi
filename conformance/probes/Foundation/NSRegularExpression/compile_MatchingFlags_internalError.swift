// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags.internalError.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingFlags_internalError(_ r: Recorder) {
    let value: NSRegularExpression.MatchingFlags = NSRegularExpression.MatchingFlags.internalError
    _ = value
    r.record("compiled", true)
}
