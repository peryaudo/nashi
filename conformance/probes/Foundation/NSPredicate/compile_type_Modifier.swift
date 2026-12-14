// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Modifier.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_type_Modifier(_ r: Recorder) {
    let _: NSComparisonPredicate.Modifier.Type = NSComparisonPredicate.Modifier.self
    r.record("compiles", true)
}
