// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_nested_negation(_ r: Recorder) {
    let predicate = NSPredicate(format: "NOT (NOT b < 4)")
    var node = predicate
    var logicalTypes: [UInt] = []
    for _ in 0..<3 {
        guard let compound = node as? NSCompoundPredicate else { break }
        logicalTypes.append(compound.compoundPredicateType.rawValue)
        guard compound.subpredicates.count == 1,
              let child = compound.subpredicates.first as? NSPredicate else {
            break
        }
        node = child
    }
    r.record("logicalTypes", logicalTypes)
    r.record("comparisonLeaf", node is NSComparisonPredicate)
}
