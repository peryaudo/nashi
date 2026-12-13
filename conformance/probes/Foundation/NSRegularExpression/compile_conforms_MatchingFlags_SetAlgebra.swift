// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.MatchingFlags:SetAlgebra.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_MatchingFlags_SetAlgebra(_ r: Recorder) {
    func require<T: SetAlgebra>(_: T.Type) {}
    require(NSRegularExpression.MatchingFlags.self)
    r.record("compiled", true)
}
