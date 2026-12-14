// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options:OptionSet.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Options_OptionSet<T: OptionSet>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Options_OptionSet(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Options_OptionSet(NSComparisonPredicate.Options.self)
    r.record("compiles", true)
}
