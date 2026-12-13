// SPDX-License-Identifier: Apache-2.0
// N1: class name of a block that captures nothing.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n1_name_nocapture(_ r: Recorder) {
    let b: @convention(block) () -> Void = { }
    let o = unsafeBitCast(b, to: AnyObject.self)
    r.record("name", NSStringFromClass(type(of: o)))
}
