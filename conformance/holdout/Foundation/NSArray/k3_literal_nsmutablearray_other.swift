// SPDX-License-Identifier: Apache-2.0
// K3: let m: NSMutableArray = ["x", 2.5, 3]: the count and whether it is an NSMutableArray at run time.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k3_literal_nsmutablearray_other(_ r: Recorder) {
    let m: NSMutableArray = ["x", 2.5, 3]
    r.record("count", m.count)
    r.record("mutable", m.isKind(of: NSMutableArray.self))
}
