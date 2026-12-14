// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_copy_comparison(_ r: Recorder) {
    let original = NSComparisonPredicate(leftExpression: NSExpression.expressionForEvaluatedObject(), rightExpression: NSExpression(forConstantValue: 4), modifier: .direct, type: .equalTo)
    let copy = original.copy() as? NSComparisonPredicate
    r.record("sameObject", copy === original)
    r.record("equal", copy.map { original.isEqual($0) } ?? false)
    r.record("secureCoding", NSComparisonPredicate.supportsSecureCoding)
}
