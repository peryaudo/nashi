// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.dotMatchesLineSeparators.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_Options_dotMatchesLineSeparators(_ r: Recorder) {
    let value: NSRegularExpression.Options = NSRegularExpression.Options.dotMatchesLineSeparators
    _ = value
    r.record("compiled", true)
}
