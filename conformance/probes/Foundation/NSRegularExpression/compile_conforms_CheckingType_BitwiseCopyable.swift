// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType:BitwiseCopyable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_CheckingType_BitwiseCopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_: T.Type) {}
    require(NSTextCheckingResult.CheckingType.self)
    r.record("compiled", true)
}
