// SPDX-License-Identifier: Apache-2.0
// N3: whether the copy of a capturing block is the same object.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n3_identity_copy_capture(_ r: Recorder) {
    var n = 1
    let b: @convention(block) () -> Void = { n += 1 }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let c = (o as! NSObject).copy() as AnyObject
    r.record("same", c === o)
    r.record("n", n)
}
