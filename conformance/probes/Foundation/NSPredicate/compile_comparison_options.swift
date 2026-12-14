// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.options.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_comparison_options(_ r: Recorder) {
    let _: (NSComparisonPredicate) -> NSComparisonPredicate.Options = { $0.options }
    r.record("compiles", true)
}
