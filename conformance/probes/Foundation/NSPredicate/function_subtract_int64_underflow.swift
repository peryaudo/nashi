// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_subtract_int64_underflow(_ r: Recorder) {
    let args = [
        NSExpression(forConstantValue: NSNumber(value: Int64.min)),
        NSExpression(forConstantValue: NSNumber(value: Int64(1))),
    ]
    let expression = NSExpression(forFunction: "from:subtract:", arguments: args)
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: nil, context: nil)
    r.record("returned", true)
    let number = result as? NSNumber
    r.record("value", number?.stringValue)
    r.record("objCType", number.map { String(cString: $0.objCType) })
}
