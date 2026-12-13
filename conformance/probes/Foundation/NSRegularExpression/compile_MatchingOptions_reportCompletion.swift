// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions.reportCompletion.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingOptions_reportCompletion(_ r: Recorder) {
    let value: NSRegularExpression.MatchingOptions = NSRegularExpression.MatchingOptions.reportCompletion
    _ = value
    r.record("compiled", true)
}
