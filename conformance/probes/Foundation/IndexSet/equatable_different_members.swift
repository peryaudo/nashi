// SPDX-License-Identifier: Apache-2.0
// Sets that differ in one member are not equal.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_equatable_different_members(_ r: Recorder) {
    let a: IndexSet = [1, 2, 3]
    let b: IndexSet = [1, 2, 4]
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
