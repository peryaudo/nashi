// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType:OptionSet.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_CheckingType_OptionSet(_ r: Recorder) {
    func require<T: OptionSet>(_: T.Type) {}
    require(NSTextCheckingResult.CheckingType.self)
    r.record("compiled", true)
}
