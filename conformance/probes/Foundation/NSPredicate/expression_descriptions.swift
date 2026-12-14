// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_descriptions(_ r: Recorder) {
    let expressions = [
        NSExpression(forConstantValue: "x"),
        NSExpression(forKeyPath: "a.b"),
        NSExpression(forVariable: "v"),
        NSExpression.expressionForEvaluatedObject(),
        NSExpression(forFunction: "sum:", arguments: [NSExpression(forConstantValue: [1, 2])]),
    ]
    r.record("descriptions", expressions.map { $0.description })
    r.record("debugDescriptions", expressions.map { $0.debugDescription })
}
