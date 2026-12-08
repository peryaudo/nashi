// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with two NSNull(): count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c4_two_null(_ r: Recorder) {
    let s = NSSet(array: [NSNull(), NSNull()])
    r.record("count", s.count)
}
