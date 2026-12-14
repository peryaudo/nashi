// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_comparison_compound_expression_evaluation(_ r: Recorder) {
    let name = NSExpression(forKeyPath: "name")
    let prefix = NSExpression(forConstantValue: "AL")
    let startsWith = NSComparisonPredicate(
        leftExpression: name, rightExpression: prefix,
        modifier: .direct, type: .beginsWith, options: .caseInsensitive)
    let excluded = NSPredicate(format: "name == %@", "Alfred")
    let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
        startsWith,
        NSCompoundPredicate(notPredicateWithSubpredicate: excluded),
    ])
    let objects = ["alice", "Alfred", "bob"].map { ["name": $0] }
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
