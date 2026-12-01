// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g4_equalRanges(_ r: Recorder) {
    let a = NSRange(location: 2, length: 3)
    let others = [NSRange(location: 2, length: 3), NSRange(location: 1, length: 3), NSRange(location: 2, length: 4)]
    r.record("NSEqualRanges", others.map { NSEqualRanges(a, $0) })
    r.record("equal_op", others.map { a == $0 })
    let e1 = NSRange(location: 1, length: 0)
    let e2 = NSRange(location: 7, length: 0)
    r.record("empty_ranges", [NSEqualRanges(e1, e2), e1 == e2])
}
