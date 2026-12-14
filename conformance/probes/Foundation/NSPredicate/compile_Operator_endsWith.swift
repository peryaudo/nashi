// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.endsWith.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_endsWith(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.endsWith
    r.record("compiles", true)
}
