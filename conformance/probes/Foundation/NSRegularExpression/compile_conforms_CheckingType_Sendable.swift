// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType:Sendable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_CheckingType_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_: T.Type) {}
    require(NSTextCheckingResult.CheckingType.self)
    r.record("compiled", true)
}
