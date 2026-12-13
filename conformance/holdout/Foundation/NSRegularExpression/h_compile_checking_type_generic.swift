// SPDX-License-Identifier: Apache-2.0
// Compile: NSTextCheckingResult.CheckingType through generic requirements.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_checking_type_generic(_ r: Recorder) {
    func require<T: OptionSet & Sendable & BitwiseCopyable>(_: T.Type) {}
    require(NSTextCheckingResult.CheckingType.self)
    let empty: NSTextCheckingResult.CheckingType = []
    _ = empty
    r.record("compiled", true)
}
