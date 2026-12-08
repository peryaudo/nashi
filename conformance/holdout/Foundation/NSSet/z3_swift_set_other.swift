// SPDX-License-Identifier: Apache-2.0
// Z3: the count of a Swift Set<NSNull> of four.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z3_swift_set_other(_ r: Recorder) {
    let s: Set<NSNull> = [NSNull(), NSNull(), NSNull(), NSNull()]
    r.record("count", s.count)
}
