// SPDX-License-Identifier: Apache-2.0
// Compile: the properties read through a function.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_instance_members(_ r: Recorder) {
    func f(_ x: NSRegularExpression) -> (String, UInt, Int) { (x.pattern, x.options.rawValue, x.numberOfCaptureGroups) }
    _ = f
    r.record("compiled", true)
}
