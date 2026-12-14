// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Operator.beginsWith.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_Operator_beginsWith(_ r: Recorder) {
    let _: NSComparisonPredicate.Operator = NSComparisonPredicate.Operator.beginsWith
    r.record("compiles", true)
}
