// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.in.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_in(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.`in`
    r.record("compiles", true)
}
