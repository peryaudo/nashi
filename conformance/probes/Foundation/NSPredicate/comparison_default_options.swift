// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_comparison_default_options(_ r: Recorder) {
    let predicate = NSComparisonPredicate(
        leftExpression: NSExpression.expressionForEvaluatedObject(),
        rightExpression: NSExpression(forConstantValue: "b"),
        modifier: .direct, type: .equalTo
    )
    r.record("options", predicate.options.rawValue)
    r.record("matches", ["b", "B"].map { predicate.evaluate(with: $0) })
}
