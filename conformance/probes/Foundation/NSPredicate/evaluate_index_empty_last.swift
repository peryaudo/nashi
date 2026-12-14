// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_empty_last(_ r: Recorder) {
    let expression = NSExpression(format: "a[LAST]")
    let object = ["a": [Int]()]
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: object, context: nil)
    r.record("returned", true)
    r.record("isNil", result == nil)
    r.record("isNSNull", result is NSNull)
    r.record("number", (result as? NSNumber)?.stringValue)
}
