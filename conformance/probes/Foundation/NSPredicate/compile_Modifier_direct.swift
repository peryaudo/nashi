// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier.direct.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Modifier_direct(_ r: Recorder) {
    let _: NSComparisonPredicate.Modifier = NSComparisonPredicate.Modifier.direct
    r.record("compiles", true)
}
