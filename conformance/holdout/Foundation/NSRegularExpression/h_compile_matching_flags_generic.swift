// SPDX-License-Identifier: Apache-2.0
// Compile: NSRegularExpression.MatchingFlags through generic requirements.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_matching_flags_generic(_ r: Recorder) {
    func require<T: OptionSet & Sendable & BitwiseCopyable>(_: T.Type) {}
    require(NSRegularExpression.MatchingFlags.self)
    let empty: NSRegularExpression.MatchingFlags = []
    _ = empty
    r.record("compiled", true)
}
