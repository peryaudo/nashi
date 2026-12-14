// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.rightExpression.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_rightExpression(_ r: Recorder) {
    let _: (NSComparisonPredicate) -> NSExpression = { $0.rightExpression }
    r.record("compiles", true)
}
