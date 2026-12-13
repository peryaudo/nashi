// SPDX-License-Identifier: Apache-2.0
// N10: class name of a file-scope block literal that captures a file-scope variable, before and after copying.
import Foundation
import ProbeKit

nonisolated(unsafe) private var counterN10 = 0
nonisolated(unsafe) private let blockFileScopeCaptureN10: @convention(block) () -> Void = { counterN10 += 1 }

func probe_Foundation_BlockClasses_n10_name_before_after_copy_filescope_capture(_ r: Recorder) {
    let o = unsafeBitCast(blockFileScopeCaptureN10, to: AnyObject.self)
    let before = NSStringFromClass(type(of: o))
    let c = (o as! NSObject).copy() as AnyObject
    r.record("before", before)
    r.record("after", NSStringFromClass(type(of: c)))
    r.record("same", c === o)
}
