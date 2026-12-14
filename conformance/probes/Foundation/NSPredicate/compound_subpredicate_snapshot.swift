// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compound_subpredicate_snapshot(_ r: Recorder) {
    let initial = NSPredicate(value: false)
    let mutable = NSMutableArray(object: initial)
    let compound = NSCompoundPredicate(orPredicateWithSubpredicates: mutable.compactMap { $0 as? NSPredicate })
    mutable.add(NSPredicate(value: true))
    r.record("count", compound.subpredicates.count)
    r.record("matches", compound.evaluate(with: nil))
}
