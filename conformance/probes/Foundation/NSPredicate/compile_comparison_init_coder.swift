// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.init(coder:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_comparison_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> NSComparisonPredicate? = NSComparisonPredicate.init(coder:)
    r.record("compiles", true)
}
