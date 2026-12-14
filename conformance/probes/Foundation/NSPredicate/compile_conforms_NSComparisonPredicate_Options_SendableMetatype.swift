// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options:SendableMetatype.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Options_SendableMetatype<T: SendableMetatype>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Options_SendableMetatype(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Options_SendableMetatype(NSComparisonPredicate.Options.self)
    r.record("compiles", true)
}
