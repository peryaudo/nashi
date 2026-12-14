// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_copy_compound(_ r: Recorder) {
    let original = NSCompoundPredicate(andPredicateWithSubpredicates: [NSPredicate(value: true)])
    let copy = original.copy() as? NSCompoundPredicate
    r.record("sameObject", copy === original)
    r.record("equal", copy.map { original.isEqual($0) } ?? false)
    r.record("secureCoding", NSCompoundPredicate.supportsSecureCoding)
}
