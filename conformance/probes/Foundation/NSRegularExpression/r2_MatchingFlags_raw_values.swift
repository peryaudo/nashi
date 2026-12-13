// SPDX-License-Identifier: Apache-2.0
// R2: the raw values of MatchingFlags.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r2_MatchingFlags_raw_values(_ r: Recorder) {
    r.record("progress", NSRegularExpression.MatchingFlags.progress.rawValue)
    r.record("completed", NSRegularExpression.MatchingFlags.completed.rawValue)
    r.record("hitEnd", NSRegularExpression.MatchingFlags.hitEnd.rawValue)
    r.record("requiredEnd", NSRegularExpression.MatchingFlags.requiredEnd.rawValue)
    r.record("internalError", NSRegularExpression.MatchingFlags.internalError.rawValue)
}
