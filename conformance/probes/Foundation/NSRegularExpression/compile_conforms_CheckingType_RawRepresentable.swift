// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType:RawRepresentable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_CheckingType_RawRepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_: T.Type) {}
    require(NSTextCheckingResult.CheckingType.self)
    r.record("compiled", true)
}
