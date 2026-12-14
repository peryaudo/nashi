// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_positive_infinity(_ r: Recorder) {
    let expression = NSExpression(format: "a[%@]", argumentArray: [NSNumber(value: Double.infinity)])
    let object = ["a": [7]]
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: object, context: nil)
    r.record("returned", true)
    r.record("isNil", result == nil)
    r.record("isNSNull", result is NSNull)
    r.record("number", (result as? NSNumber)?.stringValue)
}
