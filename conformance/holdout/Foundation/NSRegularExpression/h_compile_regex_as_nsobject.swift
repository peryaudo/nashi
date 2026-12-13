// SPDX-License-Identifier: Apache-2.0
// Compile: the class as an NSObject subclass.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_regex_as_nsobject(_ r: Recorder) {
    let type: NSObject.Type = NSRegularExpression.self
    _ = type
    r.record("compiled", true)
}
