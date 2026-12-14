// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier.any.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Modifier_any(_ r: Recorder) {
    let _: NSComparisonPredicate.Modifier = NSComparisonPredicate.Modifier.any
    r.record("compiles", true)
}
