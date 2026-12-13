// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.allowCommentsAndWhitespace.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_Options_allowCommentsAndWhitespace(_ r: Recorder) {
    let value: NSRegularExpression.Options = NSRegularExpression.Options.allowCommentsAndWhitespace
    _ = value
    r.record("compiled", true)
}
