// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier:SendableMetatype.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Modifier_SendableMetatype<T: SendableMetatype>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Modifier_SendableMetatype(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Modifier_SendableMetatype(NSComparisonPredicate.Modifier.self)
    r.record("compiles", true)
}
