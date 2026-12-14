// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_copy_expression(_ r: Recorder) {
    let original = NSExpression(forKeyPath: "a.b")
    let copy = original.copy() as? NSExpression
    r.record("sameObject", copy === original)
    r.record("equal", copy.map { original.isEqual($0) } ?? false)
    r.record("secureCoding", NSExpression.supportsSecureCoding)
}
