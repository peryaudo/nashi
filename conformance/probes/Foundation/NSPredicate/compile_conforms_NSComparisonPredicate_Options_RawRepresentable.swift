// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options:RawRepresentable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Options_RawRepresentable<T: RawRepresentable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Options_RawRepresentable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Options_RawRepresentable(NSComparisonPredicate.Options.self)
    r.record("compiles", true)
}
