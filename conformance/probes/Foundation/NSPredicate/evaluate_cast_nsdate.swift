// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_nsdate(_ r: Recorder) {
    let object = ["value": 42.5]
    r.record("beforeConstruction", true)
    let expression = NSExpression(format: "CAST(value, 'NSDate')")
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: object, context: nil)
    r.record("returned", true)
    r.record("isNil", result == nil)
    r.record("secondsSinceReferenceDate", (result as? Date)?.timeIntervalSinceReferenceDate)
    r.record("number", (result as? NSNumber)?.stringValue)
}
