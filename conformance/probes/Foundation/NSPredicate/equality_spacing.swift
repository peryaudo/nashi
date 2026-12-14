// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_equality_spacing(_ r: Recorder) {
    let left = NSPredicate(format: "a == 1")
    let right = NSPredicate(format: "a==1")
    r.record("equal", left.isEqual(right))
    r.record("sameHash", left.hash == right.hash)
}
