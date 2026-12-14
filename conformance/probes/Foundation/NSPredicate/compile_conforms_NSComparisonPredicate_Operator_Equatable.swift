// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator:Equatable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Operator_Equatable<T: Equatable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Operator_Equatable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Operator_Equatable(NSComparisonPredicate.Operator.self)
    r.record("compiles", true)
}
