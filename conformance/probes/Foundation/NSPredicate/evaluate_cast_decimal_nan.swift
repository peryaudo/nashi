// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_decimal_nan(_ r: Recorder) {
    let input = NSNumber(value: Double.nan)
    let expression = NSExpression(format: "CAST(value, 'NSDecimalNumber')")
    r.record("inputIsNaN", input.doubleValue.isNaN)
    r.record("expressionType", expression.expressionType.rawValue)
    r.record("description", expression.description)
}
