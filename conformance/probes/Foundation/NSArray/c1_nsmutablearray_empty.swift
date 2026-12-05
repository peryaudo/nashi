// SPDX-License-Identifier: Apache-2.0
// C1: NSMutableArray(): count and whether it is an NSMutableArray.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_c1_nsmutablearray_empty(_ r: Recorder) {
    let m = NSMutableArray()
    r.record("count", m.count)
    r.record("mutable", m.isKind(of: NSMutableArray.self))
}
