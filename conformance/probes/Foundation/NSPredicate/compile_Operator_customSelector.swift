// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.customSelector.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_customSelector(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.customSelector
    r.record("compiles", true)
}
