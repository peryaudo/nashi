// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_comparison_structure(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == 1")
    r.record("comparison", predicate is NSComparisonPredicate)
    if let comparison = predicate as? NSComparisonPredicate {
        r.record("leftType", comparison.leftExpression.expressionType.rawValue)
        r.record("keyPath", comparison.leftExpression.keyPath)
        r.record("rightType", comparison.rightExpression.expressionType.rawValue)
        r.record("constant", (comparison.rightExpression.constantValue as? NSNumber)?.intValue)
        r.record("operator", comparison.predicateOperatorType.rawValue)
        r.record("modifier", comparison.comparisonPredicateModifier.rawValue)
        r.record("options", comparison.options.rawValue)
    }
}
