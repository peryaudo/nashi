// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options:BitwiseCopyable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Options_BitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Options_BitwiseCopyable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Options_BitwiseCopyable(NSComparisonPredicate.Options.self)
    r.record("compiles", true)
}
