// SPDX-License-Identifier: Apache-2.0
// C10: whether NSSet() and NSSet(array: []) are one object.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c10_empty_nsset_and_empty_array(_ r: Recorder) {
    let a = NSSet()
    let b = NSSet(array: [])
    r.record("identical", a === b)
}
