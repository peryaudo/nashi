// SPDX-License-Identifier: Apache-2.0
// Compile: NSRegularExpression.MatchingOptions through generic requirements.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_matching_options_generic(_ r: Recorder) {
    func require<T: OptionSet & Sendable & BitwiseCopyable>(_: T.Type) {}
    require(NSRegularExpression.MatchingOptions.self)
    let empty: NSRegularExpression.MatchingOptions = []
    _ = empty
    r.record("compiled", true)
}
