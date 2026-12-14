// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.equalTo.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_equalTo(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.equalTo
    r.record("compiles", true)
}
