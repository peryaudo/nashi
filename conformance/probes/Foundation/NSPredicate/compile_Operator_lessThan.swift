// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.lessThan.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_lessThan(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.lessThan
    r.record("compiles", true)
}
