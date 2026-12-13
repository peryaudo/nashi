// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_type_MatchingOptions(_ r: Recorder) {
    let type: NSRegularExpression.MatchingOptions.Type = NSRegularExpression.MatchingOptions.self
    _ = type
    r.record("compiled", true)
}
