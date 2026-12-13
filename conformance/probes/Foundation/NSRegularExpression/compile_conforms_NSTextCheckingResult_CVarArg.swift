// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult:CVarArg.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSTextCheckingResult_CVarArg(_ r: Recorder) {
    func require<T: CVarArg>(_: T.Type) {}
    require(NSTextCheckingResult.self)
    r.record("compiled", true)
}
