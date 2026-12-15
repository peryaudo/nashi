// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_invalid_nsnumber(_ r: Recorder) {
    r.record("beforeConstruction", true)
    let expression = NSExpression(format: "CAST(value, 'NSNumber')")
    r.record("format", expression.description)
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: ["value": "invalid"], context: nil)
    r.record("returned", true)
    r.record("isNil", result == nil)
    r.record("isNSNull", result is NSNull)
    r.record("string", result as? String)
    let number = result as? NSNumber
    r.record("number", number?.stringValue)
    r.record("objCType", number.map { String(cString: $0.objCType) })
    r.record("isDecimalNumber", result is NSDecimalNumber)
}
