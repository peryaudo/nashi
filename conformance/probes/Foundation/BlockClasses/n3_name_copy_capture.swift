// SPDX-License-Identifier: Apache-2.0
// N3: class name of a copy of a capturing block.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n3_name_copy_capture(_ r: Recorder) {
    var n = 1
    let b: @convention(block) () -> Void = { n += 1 }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let c = (o as! NSObject).copy() as AnyObject
    r.record("name", NSStringFromClass(type(of: c)))
    r.record("n", n)
}
