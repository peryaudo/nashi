// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions.anchored.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingOptions_anchored(_ r: Recorder) {
    let value: NSRegularExpression.MatchingOptions = NSRegularExpression.MatchingOptions.anchored
    _ = value
    r.record("compiled", true)
}
