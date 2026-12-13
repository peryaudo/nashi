// SPDX-License-Identifier: Apache-2.0
// N10: class name of a capturing block literal read before copying, then of its copy.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n10_name_before_after_copy_capture(_ r: Recorder) {
    var n = 1
    let b: @convention(block) () -> Void = { n += 1 }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let before = NSStringFromClass(type(of: o))
    let c = (o as! NSObject).copy() as AnyObject
    r.record("before", before)
    r.record("after", NSStringFromClass(type(of: c)))
    r.record("n", n)
}
