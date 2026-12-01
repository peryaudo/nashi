// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g4_equalRanges_other(_ r: Recorder) {
    let a = NSRange(location: 0, length: 0)
    let others = [NSRange(location: 0, length: 0), NSRange(location: 9, length: 0), NSRange(location: 0, length: 9)]
    r.record("NSEqualRanges", others.map { NSEqualRanges(a, $0) })
    r.record("equal_op", others.map { a == $0 })
    let e1 = NSRange(location: 0, length: 0)
    let e2 = NSRange(location: 3, length: 0)
    r.record("empty_ranges", [NSEqualRanges(e1, e2), e1 == e2])
}
