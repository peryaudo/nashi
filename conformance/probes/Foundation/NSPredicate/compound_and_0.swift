// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compound_and_0(_ r: Recorder) {
    let children: [NSPredicate] = []
    r.record("before", true)
    let predicate = NSCompoundPredicate(type: .and, subpredicates: children)
    r.record("type", predicate.compoundPredicateType.rawValue)
    r.record("count", predicate.subpredicates.count)
    r.record("matches", predicate.evaluate(with: nil))
    r.record("format", predicate.predicateFormat)
}
