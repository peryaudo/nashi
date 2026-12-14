// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.lessThanOrEqualTo.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_lessThanOrEqualTo(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.lessThanOrEqualTo
    r.record("compiles", true)
}
