// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator:Sendable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Operator_Sendable<T: Sendable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Operator_Sendable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Operator_Sendable(NSComparisonPredicate.Operator.self)
    r.record("compiles", true)
}
