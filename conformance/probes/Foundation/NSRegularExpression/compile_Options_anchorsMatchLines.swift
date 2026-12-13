// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.anchorsMatchLines.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_Options_anchorsMatchLines(_ r: Recorder) {
    let value: NSRegularExpression.Options = NSRegularExpression.Options.anchorsMatchLines
    _ = value
    r.record("compiled", true)
}
