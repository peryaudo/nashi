// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.greaterThanOrEqualTo.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_greaterThanOrEqualTo(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.greaterThanOrEqualTo
    r.record("compiles", true)
}
