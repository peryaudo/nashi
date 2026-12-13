// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions.reportProgress.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_MatchingOptions_reportProgress(_ r: Recorder) {
    let value: NSRegularExpression.MatchingOptions = NSRegularExpression.MatchingOptions.reportProgress
    _ = value
    r.record("compiled", true)
}
