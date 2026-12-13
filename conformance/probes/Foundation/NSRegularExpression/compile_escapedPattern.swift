// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.escapedPattern(for:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_escapedPattern(_ r: Recorder) {
    let f: (String) -> String = NSRegularExpression.escapedPattern(for:)
    _ = f
    r.record("compiled", true)
}
