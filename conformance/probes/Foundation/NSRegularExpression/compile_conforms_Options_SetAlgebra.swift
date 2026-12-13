// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options:SetAlgebra.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_Options_SetAlgebra(_ r: Recorder) {
    func require<T: SetAlgebra>(_: T.Type) {}
    require(NSRegularExpression.Options.self)
    r.record("compiled", true)
}
