// SPDX-License-Identifier: Apache-2.0
// N10: class name of a file-scope block literal read before copying, then of its copy.
import Foundation
import ProbeKit

nonisolated(unsafe) private let blockFileScopeN10: @convention(block) () -> Void = {}

func probe_Foundation_BlockClasses_n10_name_before_after_copy_filescope(_ r: Recorder) {
    let o = unsafeBitCast(blockFileScopeN10, to: AnyObject.self)
    let before = NSStringFromClass(type(of: o))
    let c = (o as! NSObject).copy() as AnyObject
    r.record("before", before)
    r.record("after", NSStringFromClass(type(of: c)))
    r.record("same", c === o)
}
