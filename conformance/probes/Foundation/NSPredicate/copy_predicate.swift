// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_copy_predicate(_ r: Recorder) {
    let original = NSPredicate(value: true)
    let copy = original.copy() as? NSPredicate
    r.record("sameObject", copy === original)
    r.record("equal", copy.map { original.isEqual($0) } ?? false)
    r.record("secureCoding", NSPredicate.supportsSecureCoding)
}
