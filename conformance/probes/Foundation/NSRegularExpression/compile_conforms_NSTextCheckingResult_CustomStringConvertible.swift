// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult:CustomStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSTextCheckingResult_CustomStringConvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_: T.Type) {}
    require(NSTextCheckingResult.self)
    r.record("compiled", true)
}
