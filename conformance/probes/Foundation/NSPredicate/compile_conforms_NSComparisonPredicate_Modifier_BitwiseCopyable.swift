// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier:BitwiseCopyable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Modifier_BitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Modifier_BitwiseCopyable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Modifier_BitwiseCopyable(NSComparisonPredicate.Modifier.self)
    r.record("compiles", true)
}
