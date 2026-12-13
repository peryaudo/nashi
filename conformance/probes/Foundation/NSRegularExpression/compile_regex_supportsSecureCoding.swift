// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_regex_supportsSecureCoding(_ r: Recorder) {
    let value: Bool = NSRegularExpression.supportsSecureCoding
    _ = value
    r.record("compiled", true)
}
