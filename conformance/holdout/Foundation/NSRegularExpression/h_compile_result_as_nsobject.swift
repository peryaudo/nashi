// SPDX-License-Identifier: Apache-2.0
// Compile: the result class as an NSObject subclass.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_result_as_nsobject(_ r: Recorder) {
    let type: NSObject.Type = NSTextCheckingResult.self
    _ = type
    r.record("compiled", true)
}
