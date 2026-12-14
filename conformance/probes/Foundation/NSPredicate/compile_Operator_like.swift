// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.like.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_like(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.like
    r.record("compiles", true)
}
