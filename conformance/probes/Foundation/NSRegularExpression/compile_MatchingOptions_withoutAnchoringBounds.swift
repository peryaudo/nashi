// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions.withoutAnchoringBounds.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingOptions_withoutAnchoringBounds(_ r: Recorder) {
    let value: NSRegularExpression.MatchingOptions = NSRegularExpression.MatchingOptions.withoutAnchoringBounds
    _ = value
    r.record("compiled", true)
}
