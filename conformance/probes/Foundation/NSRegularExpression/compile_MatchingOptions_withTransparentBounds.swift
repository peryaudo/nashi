// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions.withTransparentBounds.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingOptions_withTransparentBounds(_ r: Recorder) {
    let value: NSRegularExpression.MatchingOptions = NSRegularExpression.MatchingOptions.withTransparentBounds
    _ = value
    r.record("compiled", true)
}
