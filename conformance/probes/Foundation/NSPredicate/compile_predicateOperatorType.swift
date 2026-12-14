// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.predicateOperatorType.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicateOperatorType(_ r: Recorder) {
    let _: (NSComparisonPredicate) -> NSComparisonPredicate.Operator = { $0.predicateOperatorType }
    r.record("compiles", true)
}
