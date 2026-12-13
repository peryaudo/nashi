// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.pattern.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_pattern(_ r: Recorder) {
    let path: KeyPath<NSRegularExpression, String> = \NSRegularExpression.pattern
    _ = path
    r.record("compiled", true)
}
