// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.contains.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_contains(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.contains
    r.record("compiles", true)
}
