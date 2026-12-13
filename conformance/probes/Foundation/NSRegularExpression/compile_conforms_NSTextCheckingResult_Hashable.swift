// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult:Hashable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_NSTextCheckingResult_Hashable(_ r: Recorder) {
    func require<T: Hashable>(_: T.Type) {}
    require(NSTextCheckingResult.self)
    r.record("compiled", true)
}
