// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.caseInsensitive.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_Options_caseInsensitive(_ r: Recorder) {
    let value: NSRegularExpression.Options = NSRegularExpression.Options.caseInsensitive
    _ = value
    r.record("compiled", true)
}
