// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier:Sendable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Modifier_Sendable<T: Sendable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Modifier_Sendable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Modifier_Sendable(NSComparisonPredicate.Modifier.self)
    r.record("compiles", true)
}
