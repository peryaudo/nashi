// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_nsstring(_ r: Recorder) {
    let object = ["value": 42]
    r.record("beforeConstruction", true)
    let expression = NSExpression(format: "CAST(value, 'NSString')")
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: object, context: nil)
    r.record("returned", true)
    r.record("isNil", result == nil)
    r.record("string", result as? String)
    r.record("number", (result as? NSNumber)?.stringValue)
}
