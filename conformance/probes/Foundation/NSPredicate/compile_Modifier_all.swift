// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier.all.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Modifier_all(_ r: Recorder) {
    let _: NSComparisonPredicate.Modifier = NSComparisonPredicate.Modifier.all
    r.record("compiles", true)
}
