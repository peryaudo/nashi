// SPDX-License-Identifier: Apache-2.0
// N4: class name of a copy of a block that captures nothing.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n4_name_copy_nocapture(_ r: Recorder) {
    let b: @convention(block) () -> Void = { }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let c = (o as! NSObject).copy() as AnyObject
    r.record("name", NSStringFromClass(type(of: c)))
}
