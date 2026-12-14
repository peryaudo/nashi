// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.init(leftExpression:rightExpression:modifier:type:options:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_comparison_init_modifier_type_options(_ r: Recorder) {
    let _: (NSExpression, NSExpression, NSComparisonPredicate.Modifier, NSComparisonPredicate.Operator, NSComparisonPredicate.Options) -> NSComparisonPredicate = NSComparisonPredicate.init(leftExpression:rightExpression:modifier:type:options:)
    r.record("compiles", true)
}
