// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_numeric_string_second(_ r: Recorder) {
    r.record("beforeConstruction", true)
    let expression = NSExpression(format: "a[%@]", argumentArray: ["1"])
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: ["a": [7, 9]], context: nil)
    r.record("returned", true)
    r.record("isNil", result == nil)
    r.record("isNSNull", result is NSNull)
    let number = result as? NSNumber
    r.record("number", number?.stringValue)
}
