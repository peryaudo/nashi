// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.useUnixLineSeparators.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_Options_useUnixLineSeparators(_ r: Recorder) {
    let value: NSRegularExpression.Options = NSRegularExpression.Options.useUnixLineSeparators
    _ = value
    r.record("compiled", true)
}
