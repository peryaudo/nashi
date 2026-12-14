// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator:BitwiseCopyable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Operator_BitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Operator_BitwiseCopyable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Operator_BitwiseCopyable(NSComparisonPredicate.Operator.self)
    r.record("compiles", true)
}
