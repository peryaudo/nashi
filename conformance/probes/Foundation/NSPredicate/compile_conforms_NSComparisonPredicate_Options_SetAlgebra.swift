// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options:SetAlgebra.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Options_SetAlgebra<T: SetAlgebra>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Options_SetAlgebra(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Options_SetAlgebra(NSComparisonPredicate.Options.self)
    r.record("compiles", true)
}
