// SPDX-License-Identifier: Apache-2.0
// C10: whether NSSet() and NSSet() are one object.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c10_two_empty_nsset(_ r: Recorder) {
    let a = NSSet()
    let b = NSSet()
    r.record("identical", a === b)
}
