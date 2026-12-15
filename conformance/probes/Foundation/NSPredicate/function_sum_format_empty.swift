// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_sum_format_empty(_ r: Recorder) {
    let expression = NSExpression(format: "sum(SELF)")
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: [Int](), context: nil)
    r.record("returned", true)
    r.record("isNil", result == nil)
    r.record("isNSNull", result is NSNull)
    let number = result as? NSNumber
    r.record("number", number?.stringValue)
    r.record("numberType", number.map { String(cString: $0.objCType) })
    r.record("array", (result as? [NSNumber])?.map { $0.stringValue }.sorted())
}
