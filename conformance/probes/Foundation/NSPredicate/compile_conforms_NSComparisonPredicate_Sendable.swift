// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate:SendableMetatype.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Sendable<T: SendableMetatype>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Sendable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Sendable(NSComparisonPredicate.self)
    r.record("compiles", true)
}
