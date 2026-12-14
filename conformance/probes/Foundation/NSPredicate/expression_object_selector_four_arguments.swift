// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class PredicateFourArgumentReceiver: NSObject {
    private(set) var received: [String] = []

    @objc(collect:second:third:fourth:)
    func collect(_ first: NSString, second: NSString, third: NSString, fourth: NSString) -> NSString {
        received = [first, second, third, fourth].map { $0 as String }
        return "returned"
    }
}

func probe_Foundation_NSPredicate_expression_object_selector_four_arguments(_ r: Recorder) {
    let receiver = PredicateFourArgumentReceiver()
    let arguments = ["red", "green", "blue", "amber"].map { NSExpression(forConstantValue: $0) }
    r.record("beforeConstruction", true)
    let expression = NSExpression(
        forFunction: NSExpression.expressionForEvaluatedObject(),
        selectorName: "collect:second:third:fourth:", arguments: arguments
    )
    r.record("beforeEvaluation", true)
    let result = expression.expressionValue(with: receiver, context: nil)
    r.record("returned", result as? String)
    r.record("received", receiver.received)
}
