// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_decimal_to_number(_ r: Recorder) {
    let input = NSDecimalNumber(string: "0.1234567890123456789", locale: Locale(identifier: "en_US_POSIX"))
    let expression = NSExpression(format: "CAST(value, 'NSNumber')")
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: ["value": input], context: nil)
    r.record("returned", true)
    let number = result as? NSNumber
    r.record("class", number.map { NSStringFromClass(type(of: $0)) })
    r.record("sameObject", number === input)
    r.record("value", number?.stringValue)
}
