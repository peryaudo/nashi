// SPDX-License-Identifier: Apache-2.0
// Compile: NSRegularExpression.Options from a raw value.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_options_raw_init(_ r: Recorder) {
    let value = NSRegularExpression.Options(rawValue: 3)
    let raw = value.rawValue
    _ = raw
    r.record("compiled", true)
}
