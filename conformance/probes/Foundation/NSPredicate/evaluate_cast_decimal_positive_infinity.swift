// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_decimal_positive_infinity(_ r: Recorder) {
    let input = NSNumber(value: Double.infinity)
    let expression = NSExpression(format: "CAST(value, 'NSDecimalNumber')")
    r.record("inputIsPositiveInfinity", input.doubleValue == .infinity)
    r.record("expressionType", expression.expressionType.rawValue)
    r.record("description", expression.description)
}
