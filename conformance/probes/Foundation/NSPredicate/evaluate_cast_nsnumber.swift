// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_nsnumber(_ r: Recorder) {
    let object = ["value": "42.5"]
    r.record("beforeConstruction", true)
    let expression = NSExpression(format: "CAST(value, 'NSNumber')")
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: object, context: nil)
    r.record("returned", true)
    r.record("isNil", result == nil)
    let number = result as? NSNumber
    r.record("number", number?.stringValue)
    r.record("objCType", number.map { String(cString: $0.objCType) })
    r.record("string", result as? String)
}
