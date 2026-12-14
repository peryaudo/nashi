// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate:SendableMetatype.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_SendableMetatype<T: SendableMetatype>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_SendableMetatype(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_SendableMetatype(NSComparisonPredicate.self)
    r.record("compiles", true)
}
