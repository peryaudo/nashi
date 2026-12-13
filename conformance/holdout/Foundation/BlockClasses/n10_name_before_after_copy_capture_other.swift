// SPDX-License-Identifier: Apache-2.0
// N10 with other captures: class name before copying a block that captures a string, then of its copy.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n10_name_before_after_copy_capture_other(_ r: Recorder) {
    let word = "nashi"
    var length = 0
    let b: @convention(block) () -> Void = { length += word.count }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let before = NSStringFromClass(type(of: o))
    let c = (o as! NSObject).copy() as AnyObject
    r.record("before", before)
    r.record("after", NSStringFromClass(type(of: c)))
    b()
    r.record("length", length)
}
