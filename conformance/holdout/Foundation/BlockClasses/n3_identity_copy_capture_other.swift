// SPDX-License-Identifier: Apache-2.0
// N3 with other captures: whether the copy of a block capturing an array is the same object.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n3_identity_copy_capture_other(_ r: Recorder) {
    var items = [3, 5]
    let b: @convention(block) (Int) -> Void = { items.append($0) }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let c = (o as! NSObject).copy() as AnyObject
    r.record("same", c === o)
    b(8)
    r.record("items", items)
}
