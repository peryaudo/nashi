// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_decimal_signed_fraction(_ r: Recorder) {
    let input = NSNumber(value: -0.3)
    let expression = NSExpression(format: "CAST(value, 'NSDecimalNumber')")
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: ["value": input], context: nil)
    r.record("returned", true)
    let number = result as? NSNumber
    r.record("class", number.map { NSStringFromClass(type(of: $0)) })
    r.record("decimalValue", (number as? NSDecimalNumber)?.stringValue)
}
