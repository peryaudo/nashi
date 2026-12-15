// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_unknown_class(_ r: Recorder) {
    let object = ["value": 42]
    r.record("beforeConstruction", true)
    let expression = NSExpression(format: "CAST(value, 'NashiPredicateProbeUnknownCastTarget')")
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: object, context: nil)
    r.record("returned", true)
    r.record("isNil", result == nil)
    r.record("isNSNull", result is NSNull)
    r.record("number", (result as? NSNumber)?.stringValue)
}
