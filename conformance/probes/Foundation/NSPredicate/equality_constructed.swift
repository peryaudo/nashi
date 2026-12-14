// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_equality_constructed(_ r: Recorder) {
    let left = NSPredicate(format: "a == 1")
    let right = NSComparisonPredicate(leftExpression: NSExpression(forKeyPath: "a"), rightExpression: NSExpression(forConstantValue: 1), modifier: .direct, type: .equalTo)
    r.record("equal", left.isEqual(right))
    r.record("sameHash", left.hash == right.hash)
}
