// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class PredicateSelectorOptionalResult: NSObject {
    @objc(objectOrNil:) func objectOrNil(_ argument: NSString) -> NSString? {
        argument.length == 0 ? nil : argument
    }
}

func probe_Foundation_NSPredicate_expression_object_selector_nil(_ r: Recorder) {
    let receiver = PredicateSelectorOptionalResult()
    let target = NSExpression.expressionForEvaluatedObject()
    for argument in ["", "present"] {
        let call = NSExpression(
            forFunction: target, selectorName: "objectOrNil:",
            arguments: [NSExpression(forConstantValue: argument)]
        )
        let value = call.expressionValue(with: receiver, context: nil)
        r.record(argument.isEmpty ? "absentIsNil" : "presentIsNil", value == nil)
    }
}
