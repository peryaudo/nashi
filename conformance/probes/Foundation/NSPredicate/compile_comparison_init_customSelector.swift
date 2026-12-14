// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.init(leftExpression:rightExpression:customSelector:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_comparison_init_customSelector(_ r: Recorder) {
    let _: (NSExpression, NSExpression, Selector) -> NSComparisonPredicate = NSComparisonPredicate.init(leftExpression:rightExpression:customSelector:)
    r.record("compiles", true)
}
