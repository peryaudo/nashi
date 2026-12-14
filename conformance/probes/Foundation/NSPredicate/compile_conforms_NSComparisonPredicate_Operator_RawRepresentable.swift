// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator:RawRepresentable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Operator_RawRepresentable<T: RawRepresentable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Operator_RawRepresentable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Operator_RawRepresentable(NSComparisonPredicate.Operator.self)
    r.record("compiles", true)
}
