// SPDX-License-Identifier: Apache-2.0
// K9: NSMutableArray(array:copyItems:), inherited: the count and whether the result is mutable.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k9_mutable_array_copyItems(_ r: Recorder) {
    let m = NSMutableArray(array: [1, 2, 3], copyItems: false)
    r.record("count", m.count)
    r.record("mutable", m.isKind(of: NSMutableArray.self))
}
