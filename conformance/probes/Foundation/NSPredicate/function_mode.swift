// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_mode(_ r: Recorder) {
    let expression = NSExpression(forFunction: "mode:", arguments: [NSExpression(forConstantValue: [2, 2, 4])])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? [NSNumber])?.map { $0.doubleValue }.sorted())
}
