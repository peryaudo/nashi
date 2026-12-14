// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options:Sendable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Options_Sendable<T: Sendable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Options_Sendable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Options_Sendable(NSComparisonPredicate.Options.self)
    r.record("compiles", true)
}
