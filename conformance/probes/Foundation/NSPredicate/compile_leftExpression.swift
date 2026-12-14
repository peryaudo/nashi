// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.leftExpression.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_leftExpression(_ r: Recorder) {
    let _: (NSComparisonPredicate) -> NSExpression = { $0.leftExpression }
    r.record("compiles", true)
}
