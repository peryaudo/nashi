// SPDX-License-Identifier: Apache-2.0
// C10: whether NSSet(array: []) and NSSet(objects: nil, count: 0) are one object.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c10_two_empty_nsset_other(_ r: Recorder) {
    let a = NSSet(array: [])
    let b = NSSet(objects: nil, count: 0)
    r.record("identical", a === b)
}
