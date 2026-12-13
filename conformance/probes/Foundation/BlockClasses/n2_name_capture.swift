// SPDX-License-Identifier: Apache-2.0
// N2: class name of a block that captures a variable.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n2_name_capture(_ r: Recorder) {
    var n = 1
    let b: @convention(block) () -> Void = { n += 1 }
    let o = unsafeBitCast(b, to: AnyObject.self)
    r.record("name", NSStringFromClass(type(of: o)))
    r.record("n", n)
}
