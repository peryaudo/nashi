// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compound_not_initializer(_ r: Recorder) {
    let child = NSPredicate(format: "SELF == 7")
    let predicate = NSCompoundPredicate(notPredicateWithSubpredicate: child)
    r.record("type", predicate.compoundPredicateType.rawValue)
    r.record("count", predicate.subpredicates.count)
    r.record("matches", [6, 7, 8].map { predicate.evaluate(with: $0) })
}
