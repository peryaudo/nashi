// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult:NSSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSTextCheckingResult_NSSecureCoding(_ r: Recorder) {
    func require<T: NSSecureCoding>(_: T.Type) {}
    require(NSTextCheckingResult.self)
    r.record("compiled", true)
}
