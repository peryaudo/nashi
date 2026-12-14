// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.notEqualTo.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_notEqualTo(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.notEqualTo
    r.record("compiles", true)
}
