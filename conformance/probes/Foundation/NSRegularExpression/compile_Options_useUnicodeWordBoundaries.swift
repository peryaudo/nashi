// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.useUnicodeWordBoundaries.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_Options_useUnicodeWordBoundaries(_ r: Recorder) {
    let value: NSRegularExpression.Options = NSRegularExpression.Options.useUnicodeWordBoundaries
    _ = value
    r.record("compiled", true)
}
