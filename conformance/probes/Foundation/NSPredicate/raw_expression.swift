// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_raw_expression(_ r: Recorder) {
    let cases: [NSExpression.ExpressionType] = [.constantValue, .evaluatedObject, .variable, .keyPath, .function, .unionSet, .intersectSet, .minusSet, .subquery, .aggregate, .anyKey, .block, .conditional]
    let values = cases.map { $0.rawValue }
    r.record("values", values)
    r.record("roundTrip", values.map { NSExpression.ExpressionType(rawValue: $0)?.rawValue == $0 })
    if let largest = values.max() {
        r.record("pastLargestAccepted", NSExpression.ExpressionType(rawValue: largest + 1) != nil)
    }
    r.record("maxAccepted", NSExpression.ExpressionType(rawValue: UInt.max) != nil)
}
