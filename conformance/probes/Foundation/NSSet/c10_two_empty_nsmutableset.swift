// SPDX-License-Identifier: Apache-2.0
// C10: whether two NSMutableSet() are one object.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c10_two_empty_nsmutableset(_ r: Recorder) {
    let a = NSMutableSet()
    let b = NSMutableSet()
    r.record("identical", a === b)
}
