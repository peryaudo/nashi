// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier:RawRepresentable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Modifier_RawRepresentable<T: RawRepresentable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Modifier_RawRepresentable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Modifier_RawRepresentable(NSComparisonPredicate.Modifier.self)
    r.record("compiles", true)
}
