// SPDX-License-Identifier: Apache-2.0
// N2 with other captures: a constant and a string.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n2_name_capture_other(_ r: Recorder) {
    let k = 5
    var s = "a"
    let b: @convention(block) () -> Void = { s += String(k) }
    let o = unsafeBitCast(b, to: AnyObject.self)
    r.record("name", NSStringFromClass(type(of: o)))
    r.record("s", s)
}
