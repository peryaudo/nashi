// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult:CustomDebugStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSTextCheckingResult_CustomDebugStringConvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_: T.Type) {}
    require(NSTextCheckingResult.self)
    r.record("compiled", true)
}
