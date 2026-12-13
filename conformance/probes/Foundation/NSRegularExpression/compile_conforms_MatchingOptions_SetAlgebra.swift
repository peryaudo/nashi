// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingOptions:SetAlgebra.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_MatchingOptions_SetAlgebra(_ r: Recorder) {
    func require<T: SetAlgebra>(_: T.Type) {}
    require(NSRegularExpression.MatchingOptions.self)
    r.record("compiled", true)
}
