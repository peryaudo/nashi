// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.init(pattern:options:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_init_pattern_options(_ r: Recorder) {
    let f: (String, NSRegularExpression.Options) throws -> NSRegularExpression = NSRegularExpression.init(pattern:options:)
    _ = f
    r.record("compiled", true)
}
