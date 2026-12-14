// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_comparison_supportsSecureCoding(_ r: Recorder) {
    let _: () -> Bool = { NSComparisonPredicate.supportsSecureCoding }
    r.record("compiles", true)
}
