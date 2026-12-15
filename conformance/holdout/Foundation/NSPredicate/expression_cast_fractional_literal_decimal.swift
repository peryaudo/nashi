// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_cast_fractional_literal_decimal(_ r: Recorder) {
    r.record("beforeConstruction", true)
    let expression = NSExpression(format: "CAST(2.5, 'NSDecimalNumber')")
    r.record("expressionType", expression.expressionType.rawValue)
    r.record("description", expression.description)
}
