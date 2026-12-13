// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_type_Options(_ r: Recorder) {
    let type: NSRegularExpression.Options.Type = NSRegularExpression.Options.self
    _ = type
    r.record("compiled", true)
}
