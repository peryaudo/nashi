// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.greaterThan.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_greaterThan(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.greaterThan
    r.record("compiles", true)
}
