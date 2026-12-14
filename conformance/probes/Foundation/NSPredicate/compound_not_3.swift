// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compound_not_3(_ r: Recorder) {
    let children: [NSPredicate] = [NSPredicate(value: false), NSPredicate(value: true), NSPredicate(value: false)]
    r.record("before", true)
    let predicate = NSCompoundPredicate(type: .not, subpredicates: children)
    r.record("type", predicate.compoundPredicateType.rawValue)
    r.record("count", predicate.subpredicates.count)
    r.record("matches", predicate.evaluate(with: nil))
    r.record("format", predicate.predicateFormat)
}
