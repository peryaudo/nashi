// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_unknown_function(_ r: Recorder) {
    r.record("before", true)
    let expression = NSExpression(forFunction: "nashiUnknownFunction:", arguments: [NSExpression(forConstantValue: [1, 2])])
    r.record("type", expression.expressionType.rawValue)
}
