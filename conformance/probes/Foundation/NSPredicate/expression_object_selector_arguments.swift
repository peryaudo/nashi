// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class PredicateSelectorArguments: NSObject {
    @objc(callZero) func callZero() -> NSString { "zero" }
    @objc(callOne:) func callOne(_ first: NSString) -> NSString { first }
    @objc(callTwo:next:) func callTwo(_ first: NSString, next second: NSString) -> NSString {
        "\(first),\(second)" as NSString
    }
    @objc(callThree:next:last:) func callThree(_ first: NSString, next second: NSString, last third: NSString) -> NSString {
        "\(first),\(second),\(third)" as NSString
    }
}

func probe_Foundation_NSPredicate_expression_object_selector_arguments(_ r: Recorder) {
    let receiver = PredicateSelectorArguments()
    let target = NSExpression.expressionForEvaluatedObject()
    let arguments = ["red", "green", "blue"].map { NSExpression(forConstantValue: $0) }
    let selectors = ["callZero", "callOne:", "callTwo:next:", "callThree:next:last:"]
    for (arity, selector) in selectors.enumerated() {
        let call = NSExpression(
            forFunction: target, selectorName: selector, arguments: Array(arguments.prefix(arity))
        )
        r.record(String(arity), call.expressionValue(with: receiver, context: nil) as? String)
    }
}
