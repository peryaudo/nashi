// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_equality_value(_ r: Recorder) {
    let left = NSPredicate(value: true)
    let right = NSPredicate(value: true)
    r.record("equal", left.isEqual(right))
    r.record("sameHash", left.hash == right.hash)
}
