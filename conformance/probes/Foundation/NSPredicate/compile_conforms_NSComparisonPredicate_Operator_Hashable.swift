// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator:Hashable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Operator_Hashable<T: Hashable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Operator_Hashable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Operator_Hashable(NSComparisonPredicate.Operator.self)
    r.record("compiles", true)
}
