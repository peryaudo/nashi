// SPDX-License-Identifier: Apache-2.0
// N3 with other captures: name of a copy of a block capturing an object.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n3_name_copy_other(_ r: Recorder) {
    let obj = NSObject()
    var hits = 0
    let b: @convention(block) () -> Void = { if obj.hash != 0 { hits += 1 } }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let c = (o as! NSObject).copy() as AnyObject
    r.record("name", NSStringFromClass(type(of: c)))
    r.record("hits", hits)
}
